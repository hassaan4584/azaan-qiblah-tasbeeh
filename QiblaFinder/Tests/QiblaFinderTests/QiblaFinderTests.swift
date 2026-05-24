//
//  QiblaFinderTests.swift
//  QiblaFinder
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Testing
@testable import QiblaFinder

struct QiblaFinderTests {
    @Test func test_qiblaDirectionCalculator_whenDestinationIsDueEast_shouldReturnNinetyDegrees() {
        let bearing = QiblaDirectionCalculator.bearing(
            from: QiblaCoordinate(latitude: 0.0, longitude: 0.0),
            to: QiblaCoordinate(latitude: 0.0, longitude: 90.0)
        )

        #expect(abs(bearing - 90.0) < 0.001)
    }

    @Test func test_qiblaDirectionCalculator_whenDestinationIsDueSouth_shouldReturnOneHundredEightyDegrees() {
        let bearing = QiblaDirectionCalculator.bearing(
            from: QiblaCoordinate(latitude: 31.0, longitude: QiblaCoordinate.kaaba.longitude),
            to: .kaaba
        )

        #expect(abs(bearing - 180.0) < 0.001)
    }

    @Test func test_qiblaDirectionCalculator_whenBearingCrossesNorth_shouldReturnShortestRelativeAngle() {
        let clockwiseAngle = QiblaDirectionCalculator.relativeAngle(qiblaBearing: 10.0, deviceHeading: 350.0)
        let counterClockwiseAngle = QiblaDirectionCalculator.relativeAngle(qiblaBearing: 350.0, deviceHeading: 10.0)

        #expect(clockwiseAngle == 20.0)
        #expect(counterClockwiseAngle == -20.0)
    }
}
