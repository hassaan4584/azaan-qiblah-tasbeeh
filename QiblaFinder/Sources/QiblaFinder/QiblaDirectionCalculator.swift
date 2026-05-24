//
//  QiblaDirectionCalculator.swift
//  QiblaFinder
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation

public enum QiblaDirectionCalculator {
    public static func bearing(from source: QiblaCoordinate, to destination: QiblaCoordinate = .kaaba) -> Double {
        let sourceLatitude = degreesToRadians(source.latitude)
        let destinationLatitude = degreesToRadians(destination.latitude)
        let longitudeDelta = degreesToRadians(destination.longitude - source.longitude)

        let y = sin(longitudeDelta) * cos(destinationLatitude)
        let x = cos(sourceLatitude) * sin(destinationLatitude)
            - sin(sourceLatitude) * cos(destinationLatitude) * cos(longitudeDelta)
        let bearing = radiansToDegrees(atan2(y, x))

        return normalizedDegrees(bearing)
    }

    public static func relativeAngle(qiblaBearing: Double, deviceHeading: Double) -> Double {
        let angle = normalizedDegrees(qiblaBearing - deviceHeading)
        return angle > 180.0 ? angle - 360.0 : angle
    }

    public static func normalizedDegrees(_ degrees: Double) -> Double {
        let normalized = degrees.truncatingRemainder(dividingBy: 360.0)
        return normalized >= 0.0 ? normalized : normalized + 360.0
    }

    private static func degreesToRadians(_ degrees: Double) -> Double {
        degrees * .pi / 180.0
    }

    private static func radiansToDegrees(_ radians: Double) -> Double {
        radians * 180.0 / .pi
    }
}
