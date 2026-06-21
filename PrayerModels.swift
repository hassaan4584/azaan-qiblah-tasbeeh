//
//  PrayerModels.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation

struct PrayerCoordinates: Equatable, Sendable {
    let latitude: Double
    let longitude: Double
}

struct PrayerCitySearchResult: Identifiable, Equatable, Sendable {
    let id: String
    let title: String
    let subtitle: String
    let latitude: Double
    let longitude: Double
    let timeZoneIdentifier: String?
}

enum Prayer: String, CaseIterable, Identifiable, Codable, Hashable, Sendable {
    case fajr
    case dhuhr
    case asr
    case maghrib
    case isha

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fajr:
            "Fajr"
        case .dhuhr:
            "Dhuhr"
        case .asr:
            "Asr"
        case .maghrib:
            "Maghrib"
        case .isha:
            "Isha"
        }
    }

    var systemImage: String {
        switch self {
        case .fajr:
            "sunrise.fill"
        case .dhuhr:
            "sun.max.fill"
        case .asr:
            "sun.min.fill"
        case .maghrib:
            "sunset.fill"
        case .isha:
            "moon.stars.fill"
        }
    }
}

enum PrayerCalculationMethod: String, CaseIterable, Identifiable, Sendable {
    case muslimWorldLeague
    case northAmerica
    case egyptian
    case ummAlQura
    case karachi

    static let defaultMethod: PrayerCalculationMethod = .muslimWorldLeague

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .muslimWorldLeague:
            "Muslim World League"
        case .northAmerica:
            "North America"
        case .egyptian:
            "Egyptian"
        case .ummAlQura:
            "Umm al-Qura"
        case .karachi:
            "Karachi"
        }
    }

    var fajrAngle: Double {
        switch self {
        case .muslimWorldLeague, .karachi:
            18.0
        case .northAmerica:
            15.0
        case .egyptian:
            19.5
        case .ummAlQura:
            18.5
        }
    }

    var ishaAngle: Double? {
        switch self {
        case .muslimWorldLeague:
            17.0
        case .northAmerica:
            15.0
        case .egyptian:
            17.5
        case .karachi:
            18.0
        case .ummAlQura:
            nil
        }
    }

    var ishaIntervalMinutes: Double? {
        switch self {
        case .ummAlQura:
            90.0
        case .muslimWorldLeague, .northAmerica, .egyptian, .karachi:
            nil
        }
    }

    var asrShadowFactor: Double { 1.0 }
}

enum HighLatitudeAdjustmentMethod: String, CaseIterable, Identifiable, Sendable {
    case angleBased
    case oneSeventhOfTheNight

    static let defaultMethod: HighLatitudeAdjustmentMethod = .angleBased

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .angleBased:
            "Angle-Based"
        case .oneSeventhOfTheNight:
            "One-Seventh of Night"
        }
    }
}

enum PrayerNotificationSound: String, CaseIterable, Identifiable, Sendable {
    case systemDefault
    case silent

    var id: String { rawValue }

    var title: String {
        switch self {
        case .systemDefault:
            "System Default"
        case .silent:
            "Silent"
        }
    }
}

struct PrayerTimeWindow: Identifiable, Equatable, Sendable {
    let prayer: Prayer
    let startTime: Date
    let endTime: Date

    var id: Prayer { prayer }

    func contains(_ date: Date) -> Bool {
        startTime <= date && date < endTime
    }
}

struct DailyPrayerSchedule: Equatable, Sendable {
    let date: Date
    let timeZone: TimeZone
    let windows: [PrayerTimeWindow]

    func window(for prayer: Prayer) -> PrayerTimeWindow? {
        windows.first { $0.prayer == prayer }
    }

    func currentWindow(at date: Date) -> PrayerTimeWindow? {
        if let currentWindow = windows.first(where: { $0.contains(date) }) {
            return currentWindow
        }

        if let fajr = window(for: .fajr), date < fajr.startTime {
            return PrayerTimeWindow(prayer: .isha, startTime: self.date, endTime: fajr.startTime)
        }

        return nil
    }

    func currentPrayer(at date: Date) -> Prayer? {
        currentWindow(at: date)?.prayer
    }

    func nextWindow(after date: Date) -> PrayerTimeWindow? {
        windows.first { date < $0.startTime }
    }
}
