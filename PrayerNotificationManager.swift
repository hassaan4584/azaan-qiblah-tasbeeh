//
//  PrayerNotificationManager.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import UserNotifications

@MainActor
final class PrayerNotificationManager {
    static let shared = PrayerNotificationManager()

    private static let requestPrefix = "prayer-time"
    private static let threadIdentifier = "daily-prayer-times"
    private let center = UNUserNotificationCenter.current()

    func requestAuthorizationIfNeeded() async -> Bool {
        let settings = await notificationSettings()

        switch settings.authorizationStatus {
        case .authorized, .provisional, .ephemeral:
            return true
        case .notDetermined:
            return await requestAuthorization()
        case .denied:
            return false
        @unknown default:
            return false
        }
    }

    func rescheduleNotifications(
        enabledPrayers: Set<Prayer>,
        calculationMethod: PrayerCalculationMethod,
        highLatitudeAdjustment: HighLatitudeAdjustmentMethod,
        coordinates: PrayerCoordinates,
        locationName: String,
        timeZone: TimeZone,
        sound: PrayerNotificationSound
    ) async {
        await removePendingPrayerNotifications()

        guard !enabledPrayers.isEmpty else {
            return
        }

        let settings = await notificationSettings()
        guard settings.authorizationStatus.allowsScheduling else {
            return
        }

        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let startOfToday = calendar.startOfDay(for: Date())
        let now = Date()

        for dayOffset in 0..<7 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfToday) else {
                continue
            }

            let schedule = PrayerTimeCalculator.schedule(
                for: date,
                coordinates: coordinates,
                method: calculationMethod,
                highLatitudeAdjustment: highLatitudeAdjustment,
                timeZone: timeZone
            )

            for window in schedule.windows where enabledPrayers.contains(window.prayer) {
                guard window.startTime > now.addingTimeInterval(30) else {
                    continue
                }

                let request = notificationRequest(for: window, calendar: calendar, sound: sound)
                try? await add(request)
            }
        }
    }

    func removeDeliveredPrayerNotifications(currentPrayer: Prayer? = nil, keeping keptIdentifier: String? = nil) async {
        let deliveredNotifications = await deliveredNotifications()
        let identifiers = deliveredNotifications.compactMap { notification -> String? in
            let identifier = notification.request.identifier
            guard identifier.hasPrefix(Self.requestPrefix), identifier != keptIdentifier else {
                return nil
            }

            if let currentPrayer,
               notification.request.content.userInfo["prayer"] as? String == currentPrayer.rawValue {
                return nil
            }

            return identifier
        }

        if !identifiers.isEmpty {
            center.removeDeliveredNotifications(withIdentifiers: identifiers)
        }
    }

    private func notificationRequest(
        for window: PrayerTimeWindow,
        calendar: Calendar,
        sound: PrayerNotificationSound
    ) -> UNNotificationRequest {
        let startTimeText = notificationTimeText(for: window.startTime, timeZone: calendar.timeZone)
        let endTimeText = notificationTimeText(for: window.endTime, timeZone: calendar.timeZone)

        let content = UNMutableNotificationContent()
        content.title = "\(window.prayer.title) time started at \(startTimeText)"
        content.body = "\(window.prayer.title) time will end at \(endTimeText)"
        content.threadIdentifier = Self.threadIdentifier
        content.userInfo = ["prayer": window.prayer.rawValue]

        if let notificationSound = sound.notificationSound {
            content.sound = notificationSound
        }

        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: window.startTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        return UNNotificationRequest(
            identifier: Self.identifier(for: window.prayer, at: window.startTime, calendar: calendar),
            content: content,
            trigger: trigger
        )
    }

    private func notificationTimeText(for date: Date, timeZone: TimeZone) -> String {
        let formatter = DateFormatter()
        formatter.locale = .current
        formatter.timeZone = timeZone
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }

    private func removePendingPrayerNotifications() async {
        let requests = await pendingNotificationRequests()
        let identifiers = requests
            .map(\.identifier)
            .filter { $0.hasPrefix(Self.requestPrefix) }

        if !identifiers.isEmpty {
            center.removePendingNotificationRequests(withIdentifiers: identifiers)
        }
    }

    private func notificationSettings() async -> UNNotificationSettings {
        await withCheckedContinuation { continuation in
            center.getNotificationSettings { settings in
                continuation.resume(returning: settings)
            }
        }
    }

    private func requestAuthorization() async -> Bool {
        await withCheckedContinuation { continuation in
            center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }

    private func pendingNotificationRequests() async -> [UNNotificationRequest] {
        await withCheckedContinuation { continuation in
            center.getPendingNotificationRequests { requests in
                continuation.resume(returning: requests)
            }
        }
    }

    private func deliveredNotifications() async -> [UNNotification] {
        await withCheckedContinuation { continuation in
            center.getDeliveredNotifications { notifications in
                continuation.resume(returning: notifications)
            }
        }
    }

    private func add(_ request: UNNotificationRequest) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            center.add(request) { error in
                if let error {
                    continuation.resume(throwing: error)
                } else {
                    continuation.resume()
                }
            }
        }
    }

    private static func identifier(for prayer: Prayer, at date: Date, calendar: Calendar) -> String {
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let year = components.year ?? 0
        let month = components.month ?? 0
        let day = components.day ?? 0
        let hour = components.hour ?? 0
        let minute = components.minute ?? 0
        return String(format: "%@.%@.%04d%02d%02d%02d%02d", requestPrefix, prayer.rawValue, year, month, day, hour, minute)
    }
}

private extension PrayerNotificationSound {
    var notificationSound: UNNotificationSound? {
        switch self {
        case .systemDefault:
            .default
        case .silent:
            nil
        }
    }
}

private extension UNAuthorizationStatus {
    var allowsScheduling: Bool {
        switch self {
        case .authorized, .provisional, .ephemeral:
            true
        case .notDetermined, .denied:
            false
        @unknown default:
            false
        }
    }
}
