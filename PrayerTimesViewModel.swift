//
//  PrayerTimesViewModel.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import Foundation
import Observation

@MainActor
@Observable
final class PrayerTimesViewModel {
    var calculationMethodRawValue: String {
        didSet { save(calculationMethodRawValue, forKey: Self.calculationMethodKey) }
    }
    var notificationSoundRawValue: String {
        didSet { save(notificationSoundRawValue, forKey: Self.notificationSoundKey) }
    }
    var enabledNotificationsRawValue: String {
        didSet { save(enabledNotificationsRawValue, forKey: Self.enabledNotificationsKey) }
    }
    var latitude: Double {
        didSet { save(latitude, forKey: Self.latitudeKey) }
    }
    var longitude: Double {
        didSet { save(longitude, forKey: Self.longitudeKey) }
    }
    var locationName: String {
        didSet { save(locationName, forKey: Self.locationNameKey) }
    }
    var showingSettings = false
    var isShowingNotificationError = false
    var notificationErrorMessage: String?

    private static let calculationMethodKey = "prayer.calculationMethod"
    private static let notificationSoundKey = "prayer.notificationSound"
    private static let enabledNotificationsKey = "prayer.enabledNotifications"
    private static let latitudeKey = "prayer.latitude"
    private static let longitudeKey = "prayer.longitude"
    private static let locationNameKey = "prayer.locationName"

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.calculationMethodRawValue = userDefaults.string(forKey: Self.calculationMethodKey) ?? PrayerCalculationMethod.defaultMethod.rawValue
        self.notificationSoundRawValue = userDefaults.string(forKey: Self.notificationSoundKey) ?? PrayerNotificationSound.systemDefault.rawValue
        self.enabledNotificationsRawValue = userDefaults.string(forKey: Self.enabledNotificationsKey) ?? ""

        let savedLatitude = userDefaults.object(forKey: Self.latitudeKey) as? Double
        let savedLongitude = userDefaults.object(forKey: Self.longitudeKey) as? Double
        self.latitude = savedLatitude ?? 21.4225
        self.longitude = savedLongitude ?? 39.8262
        self.locationName = userDefaults.string(forKey: Self.locationNameKey) ?? "Makkah"
    }

    var calculationMethod: PrayerCalculationMethod {
        PrayerCalculationMethod(rawValue: calculationMethodRawValue) ?? .defaultMethod
    }

    var notificationSound: PrayerNotificationSound {
        PrayerNotificationSound(rawValue: notificationSoundRawValue) ?? .systemDefault
    }

    var enabledNotifications: Set<Prayer> {
        get {
            Set(
                enabledNotificationsRawValue
                    .split(separator: ",")
                    .compactMap { Prayer(rawValue: String($0)) }
            )
        }
        set {
            enabledNotificationsRawValue = newValue
                .map(\.rawValue)
                .sorted()
                .joined(separator: ",")
        }
    }

    var coordinates: PrayerCoordinates {
        PrayerCoordinates(latitude: latitude, longitude: longitude)
    }

    var rescheduleKey: String {
        [
            calculationMethodRawValue,
            notificationSoundRawValue,
            enabledNotificationsRawValue,
            latitude.formatted(),
            longitude.formatted()
        ].joined(separator: "|")
    }

    func schedule(for date: Date) -> DailyPrayerSchedule {
        PrayerTimeCalculator.schedule(
            for: date,
            coordinates: coordinates,
            method: calculationMethod,
            timeZone: .current
        )
    }

    func toggleSettings() {
        showingSettings = true
    }

    func clearNotificationError() {
        isShowingNotificationError = false
        notificationErrorMessage = nil
    }

    func toggleNotification(for prayer: Prayer) {
        Task {
            var updatedPrayers = enabledNotifications

            if updatedPrayers.contains(prayer) {
                updatedPrayers.remove(prayer)
                enabledNotifications = updatedPrayers
                await rescheduleNotifications(enabledPrayers: updatedPrayers)
                return
            }

            let granted = await PrayerNotificationManager.shared.requestAuthorizationIfNeeded()
            guard granted else {
                notificationErrorMessage = "Turn on notifications in Settings to receive Azaan reminders."
                isShowingNotificationError = true
                return
            }

            updatedPrayers.insert(prayer)
            enabledNotifications = updatedPrayers
            await rescheduleNotifications(enabledPrayers: updatedPrayers)
        }
    }

    func rescheduleNotifications() async {
        await rescheduleNotifications(enabledPrayers: enabledNotifications)
    }

    func saveLocation(name: String, latitude: Double, longitude: Double) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.locationName = trimmedName.isEmpty ? "Custom Location" : trimmedName
        self.latitude = min(max(latitude, -90.0), 90.0)
        self.longitude = min(max(longitude, -180.0), 180.0)
    }

    private func rescheduleNotifications(enabledPrayers: Set<Prayer>) async {
        await PrayerNotificationManager.shared.rescheduleNotifications(
            enabledPrayers: enabledPrayers,
            calculationMethod: calculationMethod,
            coordinates: coordinates,
            timeZone: .current,
            sound: notificationSound
        )
    }

    private func save(_ value: String, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }

    private func save(_ value: Double, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }
}
