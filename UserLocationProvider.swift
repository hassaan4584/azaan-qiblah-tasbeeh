//
//  UserLocationProvider.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import CoreLocation
import Foundation

enum UserLocationError: LocalizedError {
    case missingLocationUsageDescription
    case locationServicesDisabled
    case denied
    case restricted
    case unableToFindLocation
    case requestAlreadyInProgress

    var errorDescription: String? {
        switch self {
        case .missingLocationUsageDescription:
            "Missing NSLocationWhenInUseUsageDescription in the host app."
        case .locationServicesDisabled:
            "Location services are disabled on this device."
        case .denied:
            "Location access is turned off for this app."
        case .restricted:
            "Location access is restricted on this device."
        case .unableToFindLocation:
            "Unable to find your current location."
        case .requestAlreadyInProgress:
            "A location request is already in progress."
        }
    }
}

final class UserLocationProvider: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var continuation: CheckedContinuation<CLLocation, Error>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    var authorizationStatus: CLAuthorizationStatus {
        manager.authorizationStatus
    }

    func requestCurrentLocation() async throws -> CLLocation {
        guard Bundle.main.object(forInfoDictionaryKey: "NSLocationWhenInUseUsageDescription") != nil else {
            throw UserLocationError.missingLocationUsageDescription
        }

        guard CLLocationManager.locationServicesEnabled() else {
            throw UserLocationError.locationServicesDisabled
        }

        guard continuation == nil else {
            throw UserLocationError.requestAlreadyInProgress
        }

        return try await withCheckedThrowingContinuation { continuation in
            self.continuation = continuation
            handleAuthorizationStatus(manager.authorizationStatus)
        }
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        handleAuthorizationStatus(manager.authorizationStatus)
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else {
            finish(with: .failure(UserLocationError.unableToFindLocation))
            return
        }

        finish(with: .success(location))
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        finish(with: .failure(error))
    }

    private func handleAuthorizationStatus(_ status: CLAuthorizationStatus) {
        guard continuation != nil else {
            return
        }

        switch status {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .authorizedAlways, .authorizedWhenInUse:
            manager.requestLocation()
        case .denied:
            finish(with: .failure(UserLocationError.denied))
        case .restricted:
            finish(with: .failure(UserLocationError.restricted))
        @unknown default:
            finish(with: .failure(UserLocationError.unableToFindLocation))
        }
    }

    private func finish(with result: Result<CLLocation, Error>) {
        guard let continuation else {
            return
        }

        self.continuation = nil

        switch result {
        case .success(let location):
            continuation.resume(returning: location)
        case .failure(let error):
            continuation.resume(throwing: error)
        }
    }
}
