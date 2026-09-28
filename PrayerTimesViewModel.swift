//
//  PrayerTimesViewModel.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import CoreLocation
import Foundation
import Observation

@MainActor
@Observable
final class PrayerTimesViewModel {
    var calculationMethodRawValue: String {
        didSet { save(calculationMethodRawValue, forKey: Self.calculationMethodKey) }
    }
    var highLatitudeAdjustmentRawValue: String {
        didSet { save(highLatitudeAdjustmentRawValue, forKey: Self.highLatitudeAdjustmentKey) }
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
    var selectedCityTimeZoneIdentifier: String {
        didSet { save(selectedCityTimeZoneIdentifier, forKey: Self.selectedCityTimeZoneKey) }
    }
    var usesSelectedCityTimeZone: Bool {
        didSet { save(usesSelectedCityTimeZone, forKey: Self.usesSelectedCityTimeZoneKey) }
    }
    var showingSettings = false
    var isShowingNotificationError = false
    var notificationErrorMessage: String?
    var isShowingLocationError = false
    var locationErrorMessage: String?
    private(set) var isLoadingCurrentCity = false
    private(set) var isSearchingCity = false
    private(set) var citySearchResults: [PrayerCitySearchResult] = []
    private(set) var citySearchErrorMessage: String?

    private static let calculationMethodKey = "prayer.calculationMethod"
    private static let highLatitudeAdjustmentKey = "prayer.highLatitudeAdjustment"
    private static let notificationSoundKey = "prayer.notificationSound"
    private static let enabledNotificationsKey = "prayer.enabledNotifications"
    private static let latitudeKey = "prayer.latitude"
    private static let longitudeKey = "prayer.longitude"
    private static let locationNameKey = "prayer.locationName"
    private static let selectedCityTimeZoneKey = "prayer.selectedCityTimeZone"
    private static let usesSelectedCityTimeZoneKey = "prayer.usesSelectedCityTimeZone"

    private let userDefaults: UserDefaults
    private let locationProvider: UserLocationProvider
    private let geocoder = CLGeocoder()
    private let citySearchGeocoder = CLGeocoder()
    private var citySearchGeneration = 0

    init(
        userDefaults: UserDefaults = .standard,
        locationProvider: UserLocationProvider? = nil
    ) {
        self.userDefaults = userDefaults
        self.locationProvider = locationProvider ?? UserLocationProvider()
        self.calculationMethodRawValue = userDefaults.string(forKey: Self.calculationMethodKey) ?? PrayerCalculationMethod.defaultMethod.rawValue
        self.highLatitudeAdjustmentRawValue = userDefaults.string(forKey: Self.highLatitudeAdjustmentKey) ?? HighLatitudeAdjustmentMethod.defaultMethod.rawValue
        self.notificationSoundRawValue = userDefaults.string(forKey: Self.notificationSoundKey) ?? PrayerNotificationSound.systemDefault.rawValue
        self.enabledNotificationsRawValue = userDefaults.string(forKey: Self.enabledNotificationsKey) ?? ""

        let savedLatitude = userDefaults.object(forKey: Self.latitudeKey) as? Double
        let savedLongitude = userDefaults.object(forKey: Self.longitudeKey) as? Double
        self.latitude = savedLatitude ?? 21.4225
        self.longitude = savedLongitude ?? 39.8262
        self.locationName = userDefaults.string(forKey: Self.locationNameKey) ?? "Makkah"
        self.selectedCityTimeZoneIdentifier = userDefaults.string(forKey: Self.selectedCityTimeZoneKey) ?? "Asia/Riyadh"
        self.usesSelectedCityTimeZone = userDefaults.object(forKey: Self.usesSelectedCityTimeZoneKey) as? Bool ?? false
    }

    var calculationMethod: PrayerCalculationMethod {
        PrayerCalculationMethod(rawValue: calculationMethodRawValue) ?? .defaultMethod
    }

    var highLatitudeAdjustment: HighLatitudeAdjustmentMethod {
        HighLatitudeAdjustmentMethod(rawValue: highLatitudeAdjustmentRawValue) ?? .defaultMethod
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

    var selectedCityTimeZone: TimeZone? {
        TimeZone(identifier: selectedCityTimeZoneIdentifier)
    }

    var scheduleTimeZone: TimeZone {
        guard usesSelectedCityTimeZone, let selectedCityTimeZone else {
            return .current
        }

        return selectedCityTimeZone
    }

    var scheduleTimeZoneDisplayName: String {
        Self.displayName(for: scheduleTimeZone)
    }

    var rescheduleKey: String {
        [
            calculationMethodRawValue,
            highLatitudeAdjustmentRawValue,
            notificationSoundRawValue,
            enabledNotificationsRawValue,
            latitude.formatted(),
            longitude.formatted(),
            selectedCityTimeZoneIdentifier,
            usesSelectedCityTimeZone.description
        ].joined(separator: "|")
    }

    func schedule(for date: Date) -> DailyPrayerSchedule {
        PrayerTimeCalculator.schedule(
            for: date,
            coordinates: coordinates,
            method: calculationMethod,
            highLatitudeAdjustment: highLatitudeAdjustment,
            timeZone: scheduleTimeZone
        )
    }

    func toggleSettings() {
        showingSettings = true
    }

    func clearNotificationError() {
        isShowingNotificationError = false
        notificationErrorMessage = nil
    }

    func clearLocationError() {
        isShowingLocationError = false
        locationErrorMessage = nil
    }

    func refreshCurrentCityIfAuthorized() {
        switch locationProvider.authorizationStatus {
        case .authorizedAlways, .authorizedWhenInUse:
            useCurrentCity()
        case .notDetermined, .denied, .restricted:
            break
        @unknown default:
            break
        }
    }

    func useCurrentCity() {
        guard !isLoadingCurrentCity else {
            return
        }

        Task {
            await updateCurrentCity()
        }
    }

    func searchCities(matching query: String) {
        let trimmedQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            clearCitySearchResults()
            return
        }

        Task {
            await updateCitySearchResults(matching: trimmedQuery)
        }
    }

    func clearCitySearchResults() {
        citySearchGeneration += 1
        citySearchGeocoder.cancelGeocode()
        isSearchingCity = false
        citySearchResults = []
        citySearchErrorMessage = nil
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

    func rescheduleLiveActivities() async {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = scheduleTimeZone
        let startOfToday = calendar.startOfDay(for: Date())
        let now = Date()
        var windows: [PrayerTimeWindow] = []

        for dayOffset in 0..<2 {
            guard let date = calendar.date(byAdding: .day, value: dayOffset, to: startOfToday) else {
                continue
            }

            let schedule = PrayerTimeCalculator.schedule(
                for: date,
                coordinates: coordinates,
                method: calculationMethod,
                highLatitudeAdjustment: highLatitudeAdjustment,
                timeZone: scheduleTimeZone
            )

            for window in schedule.windows where window.endTime > now.addingTimeInterval(30) {
                windows.append(window)
            }
        }

        await PrayerLiveActivityManager.shared.rescheduleActivities(
            for: windows,
            locationName: locationName,
            now: now
        )
    }

    func saveLocation(
        name: String,
        latitude: Double,
        longitude: Double,
        timeZoneIdentifier: String? = nil
    ) {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.locationName = trimmedName.isEmpty ? "Custom Location" : trimmedName
        self.latitude = min(max(latitude, -90.0), 90.0)
        self.longitude = min(max(longitude, -180.0), 180.0)

        if let timeZoneIdentifier {
            self.selectedCityTimeZoneIdentifier = timeZoneIdentifier
        }
    }

    private func updateCurrentCity() async {
        isLoadingCurrentCity = true
        clearLocationError()

        do {
            let location = try await locationProvider.requestCurrentLocation()
            try Task.checkCancellation()
            let cityDetails = try await reverseGeocodeCityDetails(for: location)
            try Task.checkCancellation()
            saveLocation(
                name: cityDetails.name,
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                timeZoneIdentifier: cityDetails.timeZoneIdentifier
            )
        } catch is CancellationError {
            geocoder.cancelGeocode()
        } catch {
            locationErrorMessage = error.localizedDescription
            isShowingLocationError = true
        }

        isLoadingCurrentCity = false
    }

    private func reverseGeocodeCityDetails(for location: CLLocation) async throws -> (name: String, timeZoneIdentifier: String?) {
        try await withCheckedThrowingContinuation { continuation in
            geocoder.reverseGeocodeLocation(location) { placemarks, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let placemark = placemarks?.first else {
                    continuation.resume(throwing: UserLocationError.unableToFindLocation)
                    return
                }

                continuation.resume(returning: (
                    name: Self.cityName(from: placemark),
                    timeZoneIdentifier: placemark.timeZone?.identifier
                ))
            }
        }
    }

    private nonisolated static func cityName(from placemark: CLPlacemark) -> String {
        placemark.locality
            ?? placemark.subAdministrativeArea
            ?? placemark.administrativeArea
            ?? placemark.country
            ?? "Current Location"
    }

    private func updateCitySearchResults(matching query: String) async {
        citySearchGeneration += 1
        let generation = citySearchGeneration

        isSearchingCity = true
        citySearchErrorMessage = nil
        citySearchResults = []
        citySearchGeocoder.cancelGeocode()

        do {
            let placemarks = try await geocodeCitySearch(query)
            try Task.checkCancellation()

            guard generation == citySearchGeneration else {
                return
            }

            citySearchResults = Array(
                placemarks
                    .compactMap(Self.citySearchResult(from:))
                    .uniquedByID()
                    .prefix(8)
            )
            citySearchErrorMessage = citySearchResults.isEmpty ? "No matching cities found." : nil
        } catch is CancellationError {
            citySearchGeocoder.cancelGeocode()
        } catch {
            guard generation == citySearchGeneration else {
                return
            }

            citySearchResults = []
            citySearchErrorMessage = error.localizedDescription
        }

        if generation == citySearchGeneration {
            isSearchingCity = false
        }
    }

    private func geocodeCitySearch(_ query: String) async throws -> [CLPlacemark] {
        try await withCheckedThrowingContinuation { continuation in
            citySearchGeocoder.geocodeAddressString(query) { placemarks, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                continuation.resume(returning: placemarks ?? [])
            }
        }
    }

    private nonisolated static func citySearchResult(from placemark: CLPlacemark) -> PrayerCitySearchResult? {
        guard let coordinate = placemark.location?.coordinate else {
            return nil
        }

        let title = cityName(from: placemark)
        let subtitle = [
            placemark.administrativeArea,
            placemark.country
        ]
            .compactMap { $0 }
            .filter { $0 != title }
            .joined(separator: ", ")

        return PrayerCitySearchResult(
            id: "\(title)-\(coordinate.latitude)-\(coordinate.longitude)",
            title: title,
            subtitle: subtitle,
            latitude: coordinate.latitude,
            longitude: coordinate.longitude,
            timeZoneIdentifier: placemark.timeZone?.identifier
        )
    }

    private func rescheduleNotifications(enabledPrayers: Set<Prayer>) async {
        await PrayerNotificationManager.shared.rescheduleNotifications(
            enabledPrayers: enabledPrayers,
            calculationMethod: calculationMethod,
            highLatitudeAdjustment: highLatitudeAdjustment,
            coordinates: coordinates,
            locationName: locationName,
            timeZone: scheduleTimeZone,
            sound: notificationSound
        )
    }

    private func save(_ value: String, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }

    private func save(_ value: Double, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }

    private func save(_ value: Bool, forKey key: String) {
        userDefaults.set(value, forKey: key)
    }

    private nonisolated static func displayName(for timeZone: TimeZone) -> String {
        timeZone.localizedName(for: .shortGeneric, locale: .current) ?? timeZone.identifier
    }
}

private extension Array where Element == PrayerCitySearchResult {
    func uniquedByID() -> [PrayerCitySearchResult] {
        var seenIDs = Set<String>()

        return filter { result in
            seenIDs.insert(result.id).inserted
        }
    }
}
