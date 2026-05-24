//
//  QiblaModels.swift
//  QiblaFinder
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import CoreLocation
import Foundation

public struct QiblaCoordinate: Equatable, Sendable {
    public static let kaaba = QiblaCoordinate(latitude: 21.422487, longitude: 39.826206)

    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }

    var locationCoordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

public struct QiblaFinderConfiguration: Sendable {
    public let navigationTitle: String
    public let introTitle: String
    public let introMessage: String
    public let findButtonTitle: String
    public let targetCoordinate: QiblaCoordinate
    public let desiredLocationAccuracy: CLLocationAccuracy
    public let requiresCameraPermission: Bool
    public let introCompletionStorageKey: String

    public init(
        navigationTitle: String = "Qibla Direction",
        introTitle: String = "Find Qibla Direction",
        introMessage: String = "The finder uses your current location and compass heading to point toward the Kaaba. Camera access can be used later for an augmented direction overlay.",
        findButtonTitle: String = "Find Direction",
        targetCoordinate: QiblaCoordinate = .kaaba,
        desiredLocationAccuracy: CLLocationAccuracy = kCLLocationAccuracyHundredMeters,
        requiresCameraPermission: Bool = true,
        introCompletionStorageKey: String = "qiblaFinder.hasCompletedIntro"
    ) {
        self.navigationTitle = navigationTitle
        self.introTitle = introTitle
        self.introMessage = introMessage
        self.findButtonTitle = findButtonTitle
        self.targetCoordinate = targetCoordinate
        self.desiredLocationAccuracy = desiredLocationAccuracy
        self.requiresCameraPermission = requiresCameraPermission
        self.introCompletionStorageKey = introCompletionStorageKey
    }
}

public struct QiblaDirectionSnapshot: Equatable, Sendable {
    public let userCoordinate: QiblaCoordinate
    public let qiblaBearing: Double
    public let deviceHeading: Double?
    public let relativeAngle: Double?

    public init(
        userCoordinate: QiblaCoordinate,
        qiblaBearing: Double,
        deviceHeading: Double?,
        relativeAngle: Double?
    ) {
        self.userCoordinate = userCoordinate
        self.qiblaBearing = qiblaBearing
        self.deviceHeading = deviceHeading
        self.relativeAngle = relativeAngle
    }
}

enum QiblaFinderPhase: Equatable {
    case idle
    case requestingPermissions
    case locating
    case finding
    case unavailable(String)

    var statusText: String {
        switch self {
        case .idle:
            "Ready to find the Qibla direction."
        case .requestingPermissions:
            "Requesting access..."
        case .locating:
            "Finding your location..."
        case .finding:
            "Point the top of your phone toward the arrow."
        case .unavailable(let message):
            message
        }
    }
}
