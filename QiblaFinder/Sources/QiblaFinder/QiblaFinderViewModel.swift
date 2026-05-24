//
//  QiblaFinderViewModel.swift
//  QiblaFinder
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import AVFoundation
import CoreLocation
import Foundation

@MainActor
final class QiblaFinderViewModel: NSObject, ObservableObject {
    @Published private(set) var phase: QiblaFinderPhase = .idle
    @Published private(set) var snapshot: QiblaDirectionSnapshot?
    @Published private(set) var cameraPermissionGranted = false

    private let configuration: QiblaFinderConfiguration
    private let locationManager = CLLocationManager()
    private var locationContinuation: CheckedContinuation<CLLocation, Error>?
    private var lastLocation: CLLocation?

    init(configuration: QiblaFinderConfiguration) {
        self.configuration = configuration
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = configuration.desiredLocationAccuracy
        locationManager.headingFilter = 1
    }

    func startFindingDirection() async {
        phase = .requestingPermissions

        guard await requestCameraPermissionIfNeeded() else {
            phase = .unavailable("Camera access is needed before the Qibla finder can start.")
            return
        }

        do {
            phase = .locating
            let location = try await requestCurrentLocation()
            lastLocation = location
            updateSnapshot(location: location, heading: Self.headingDegrees(from: locationManager.heading))

            #if os(iOS)
            if CLLocationManager.headingAvailable() {
                locationManager.startUpdatingHeading()
                phase = .finding
            } else {
                phase = .unavailable("Compass heading is not available on this device.")
            }
            #else
            phase = .unavailable("Compass heading is not available on this platform.")
            #endif
        } catch {
            phase = .unavailable(error.localizedDescription)
        }
    }

    func stopFindingDirection() {
        #if os(iOS)
        locationManager.stopUpdatingHeading()
        #endif
        phase = .idle
    }

    private func requestCameraPermissionIfNeeded() async -> Bool {
        guard configuration.requiresCameraPermission else {
            cameraPermissionGranted = true
            return true
        }

        guard Bundle.main.object(forInfoDictionaryKey: "NSCameraUsageDescription") != nil else {
            cameraPermissionGranted = false
            return false
        }

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            cameraPermissionGranted = true
            return true
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            cameraPermissionGranted = granted
            return granted
        case .denied, .restricted:
            cameraPermissionGranted = false
            return false
        @unknown default:
            cameraPermissionGranted = false
            return false
        }
    }

    private func requestCurrentLocation() async throws -> CLLocation {
        guard Bundle.main.object(forInfoDictionaryKey: "NSLocationWhenInUseUsageDescription") != nil else {
            throw QiblaFinderError.missingLocationUsageDescription
        }

        guard CLLocationManager.locationServicesEnabled() else {
            throw QiblaFinderError.locationServicesDisabled
        }

        guard locationContinuation == nil else {
            throw QiblaFinderError.requestAlreadyInProgress
        }

        return try await withCheckedThrowingContinuation { continuation in
            locationContinuation = continuation
            handleAuthorizationStatus(locationManager.authorizationStatus)
        }
    }

    private func handleAuthorizationStatus(_ status: CLAuthorizationStatus) {
        guard locationContinuation != nil else {
            return
        }

        switch status {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            locationManager.requestLocation()
        case .denied:
            finishLocationRequest(with: .failure(QiblaFinderError.locationAccessDenied))
        case .restricted:
            finishLocationRequest(with: .failure(QiblaFinderError.locationAccessRestricted))
        @unknown default:
            finishLocationRequest(with: .failure(QiblaFinderError.locationUnavailable))
        }
    }

    private func finishLocationRequest(with result: Result<CLLocation, Error>) {
        guard let locationContinuation else {
            return
        }

        self.locationContinuation = nil

        switch result {
        case .success(let location):
            locationContinuation.resume(returning: location)
        case .failure(let error):
            locationContinuation.resume(throwing: error)
        }
    }

    private func updateSnapshot(location: CLLocation, heading: Double?) {
        let userCoordinate = QiblaCoordinate(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude
        )
        let bearing = QiblaDirectionCalculator.bearing(
            from: userCoordinate,
            to: configuration.targetCoordinate
        )
        let relativeAngle = heading.map {
            QiblaDirectionCalculator.relativeAngle(qiblaBearing: bearing, deviceHeading: $0)
        }

        snapshot = QiblaDirectionSnapshot(
            userCoordinate: userCoordinate,
            qiblaBearing: bearing,
            deviceHeading: heading,
            relativeAngle: relativeAngle
        )
    }

    private nonisolated static func headingDegrees(from heading: CLHeading?) -> Double? {
        guard let heading else {
            return nil
        }

        if heading.trueHeading >= 0.0 {
            return heading.trueHeading
        }

        if heading.magneticHeading >= 0.0 {
            return heading.magneticHeading
        }

        return nil
    }
}

extension QiblaFinderViewModel: CLLocationManagerDelegate {
    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus

        Task { @MainActor in
            handleAuthorizationStatus(status)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else {
            Task { @MainActor in
                finishLocationRequest(with: .failure(QiblaFinderError.locationUnavailable))
            }
            return
        }

        let headingDegrees = Self.headingDegrees(from: manager.heading)

        Task { @MainActor in
            lastLocation = location
            finishLocationRequest(with: .success(location))
            updateSnapshot(location: location, heading: headingDegrees)
        }
    }

    #if os(iOS)
    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateHeading heading: CLHeading) {
        let headingDegrees = Self.headingDegrees(from: heading)

        Task { @MainActor in
            guard let lastLocation else {
                return
            }

            updateSnapshot(location: lastLocation, heading: headingDegrees)
        }
    }
    #endif

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            finishLocationRequest(with: .failure(error))
        }
    }
}

private enum QiblaFinderError: LocalizedError {
    case missingLocationUsageDescription
    case locationServicesDisabled
    case locationAccessDenied
    case locationAccessRestricted
    case locationUnavailable
    case requestAlreadyInProgress

    var errorDescription: String? {
        switch self {
        case .missingLocationUsageDescription:
            "Missing NSLocationWhenInUseUsageDescription in the host app."
        case .locationServicesDisabled:
            "Location services are disabled on this device."
        case .locationAccessDenied:
            "Location access is turned off for this app."
        case .locationAccessRestricted:
            "Location access is restricted on this device."
        case .locationUnavailable:
            "Unable to find your current location."
        case .requestAlreadyInProgress:
            "A Qibla direction request is already in progress."
        }
    }
}
