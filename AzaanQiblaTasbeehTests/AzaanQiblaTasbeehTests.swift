//
//  AzaanQiblaTasbeehTests.swift
//  AzaanQiblaTasbeehTests
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import Testing
@testable import AzaanQiblaTasbeeh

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
}
