//
//  AzaanQiblaTasbeehTests.swift
//  AzaanQiblaTasbeehTests
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import Testing
@testable import AzaanQiblaTasbeeh

#if canImport(QiblaFinder)
import QiblaFinder
#endif

struct AzaanQiblaTasbeehTests {
    @Test func test_prayerTimeCalculator_whenGeneratingDailySchedule_shouldCreateOrderedPrayerWindows() async throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Riyadh") ?? .current
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 20)))
        let schedule = PrayerTimeCalculator.schedule(
            for: date,
            coordinates: PrayerCoordinates(latitude: 21.4225, longitude: 39.8262),
            method: .muslimWorldLeague,
            timeZone: calendar.timeZone
        )

        #expect(schedule.windows.map(\.prayer) == [.fajr, .dhuhr, .asr, .maghrib, .isha])

        for window in schedule.windows {
            #expect(window.startTime < window.endTime)
        }

        let starts = schedule.windows.map(\.startTime)
        #expect(starts == starts.sorted())

        calendar.timeZone = TimeZone(identifier: "Europe/Berlin") ?? .current
        let berlinDate = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 24)))
        let startOfNextBerlinDay = try #require(calendar.date(byAdding: .day, value: 1, to: berlinDate))
        let berlinSchedule = PrayerTimeCalculator.schedule(
            for: berlinDate,
            coordinates: PrayerCoordinates(latitude: 52.52, longitude: 13.405),
            method: .muslimWorldLeague,
            timeZone: calendar.timeZone
        )

        for window in berlinSchedule.windows {
            #expect(window.startTime < window.endTime)
        }

        let berlinStarts = berlinSchedule.windows.map(\.startTime)
        let berlinFajr = try #require(berlinSchedule.window(for: .fajr))
        let berlinIsha = try #require(berlinSchedule.window(for: .isha))

        #expect(berlinStarts == berlinStarts.sorted())
        #expect(berlinIsha.startTime < startOfNextBerlinDay)
        #expect(startOfNextBerlinDay < berlinIsha.endTime)

        let oneSeventhBerlinSchedule = PrayerTimeCalculator.schedule(
            for: berlinDate,
            coordinates: PrayerCoordinates(latitude: 52.52, longitude: 13.405),
            method: .muslimWorldLeague,
            highLatitudeAdjustment: .oneSeventhOfTheNight,
            timeZone: calendar.timeZone
        )

        for window in oneSeventhBerlinSchedule.windows {
            #expect(window.startTime < window.endTime)
        }

        let oneSeventhBerlinStarts = oneSeventhBerlinSchedule.windows.map(\.startTime)
        let oneSeventhBerlinFajr = try #require(oneSeventhBerlinSchedule.window(for: .fajr))
        let oneSeventhBerlinIsha = try #require(oneSeventhBerlinSchedule.window(for: .isha))

        #expect(oneSeventhBerlinStarts == oneSeventhBerlinStarts.sorted())
        #expect(berlinFajr.startTime < oneSeventhBerlinFajr.startTime)
        #expect(oneSeventhBerlinIsha.startTime < berlinIsha.startTime)
    }

    @Test func test_dailyPrayerSchedule_whenDateFallsInsideWindow_shouldReturnCurrentPrayer() async throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Asia/Riyadh") ?? .current
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 5, day: 20)))
        let schedule = PrayerTimeCalculator.schedule(
            for: date,
            coordinates: PrayerCoordinates(latitude: 21.4225, longitude: 39.8262),
            method: .muslimWorldLeague,
            timeZone: calendar.timeZone
        )
        let dhuhr = try #require(schedule.window(for: .dhuhr))
        let duringDhuhr = dhuhr.startTime.addingTimeInterval(60)

        #expect(schedule.currentPrayer(at: duringDhuhr) == .dhuhr)
    }

    @Test @MainActor func test_qiblaDirectionTabViewModel_whenCreatingFinderConfiguration_shouldNotRequireCameraPermission() {
        #if canImport(QiblaFinder)
        let viewModel = QiblaDirectionTabViewModel()

        #expect(viewModel.configuration.requiresCameraPermission == false)
        #endif
    }
}
