//
//  PrayerTimesView.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 20.05.26.
//

import SwiftUI

struct PrayerTimesView: View {
    @State private var viewModel = PrayerTimesViewModel()

    var body: some View {
        @Bindable var viewModel = viewModel

        NavigationStack {
            TimelineView(.periodic(from: .now, by: 30)) { timeline in
                PrayerScheduleContent(
                    date: timeline.date,
                    schedule: viewModel.schedule(for: timeline.date),
                    calculationMethod: $viewModel.calculationMethodRawValue,
                    enabledNotifications: viewModel.enabledNotifications,
                    locationName: viewModel.locationName,
                    isLoadingCurrentCity: viewModel.isLoadingCurrentCity,
                    timeZoneName: viewModel.scheduleTimeZoneDisplayName,
                    onUseCurrentCity: viewModel.useCurrentCity,
                    onToggleNotification: viewModel.toggleNotification(for:),
                    onStartLiveActivity: viewModel.startLiveActivity(for:)
                )
            }
            .navigationTitle("Prayer Times")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.toggleSettings()
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $viewModel.showingSettings) {
                PrayerSettingsView(
                    calculationMethodRawValue: $viewModel.calculationMethodRawValue,
                    highLatitudeAdjustmentRawValue: $viewModel.highLatitudeAdjustmentRawValue,
                    notificationSoundRawValue: $viewModel.notificationSoundRawValue,
                    latitude: $viewModel.latitude,
                    longitude: $viewModel.longitude,
                    locationName: $viewModel.locationName,
                    selectedCityTimeZoneIdentifier: $viewModel.selectedCityTimeZoneIdentifier,
                    usesSelectedCityTimeZone: $viewModel.usesSelectedCityTimeZone,
                    citySearchResults: viewModel.citySearchResults,
                    isSearchingCity: viewModel.isSearchingCity,
                    citySearchErrorMessage: viewModel.citySearchErrorMessage,
                    onSearchCities: viewModel.searchCities(matching:),
                    onClearCitySearch: viewModel.clearCitySearchResults
                )
            }
            .alert("Notifications Not Enabled", isPresented: $viewModel.isShowingNotificationError) {
                Button("OK", role: .cancel, action: viewModel.clearNotificationError)
            } message: {
                Text(viewModel.notificationErrorMessage ?? "Notification permission was not granted.")
            }
            .alert("Location Unavailable", isPresented: $viewModel.isShowingLocationError) {
                Button("OK", role: .cancel, action: viewModel.clearLocationError)
            } message: {
                Text(viewModel.locationErrorMessage ?? "Unable to find your current city.")
            }
            .task {
                viewModel.refreshCurrentCityIfAuthorized()
            }
            .task(id: viewModel.rescheduleKey) {
                await viewModel.rescheduleNotifications()
            }
        }
    }
}

private struct PrayerScheduleContent: View {
    let date: Date
    let schedule: DailyPrayerSchedule
    @Binding var calculationMethod: String
    let enabledNotifications: Set<Prayer>
    let locationName: String
    let isLoadingCurrentCity: Bool
    let timeZoneName: String
    let onUseCurrentCity: () -> Void
    let onToggleNotification: (Prayer) -> Void
    let onStartLiveActivity: (Prayer) -> Void

    private var currentPrayer: Prayer? {
        currentWindow?.prayer
    }

    private var currentWindow: PrayerTimeWindow? {
        schedule.currentWindow(at: date)
    }

    private var nextWindow: PrayerTimeWindow? {
        schedule.nextWindow(after: date)
    }

    var body: some View {
        List {
            Section {
                PrayerSummaryHeader(
                    currentPrayer: currentPrayer,
                    currentWindow: currentWindow,
                    nextWindow: nextWindow,
                    locationName: locationName,
                    isLoadingCurrentCity: isLoadingCurrentCity,
                    calculationMethodName: selectedCalculationMethod.displayName,
                    timeZoneName: timeZoneName,
                    date: date,
                    timeZone: schedule.timeZone,
                    onUseCurrentCity: onUseCurrentCity
                )
                .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16))
            }

            Section("Calculation") {
                Picker("Method", selection: $calculationMethod) {
                    ForEach(PrayerCalculationMethod.allCases) { method in
                        Text(method.displayName).tag(method.rawValue)
                    }
                }
            }

            Section("Today") {
                ForEach(schedule.windows) { window in
                    PrayerTimeRow(
                        date: date,
                        window: window,
                        isCurrentPrayer: currentPrayer == window.prayer,
                        currentPrayerEndTime: currentPrayer == window.prayer ? currentWindow?.endTime : nil,
                        timeZone: schedule.timeZone,
                        notificationsEnabled: enabledNotifications.contains(window.prayer),
                        onToggleNotification: { onToggleNotification(window.prayer) },
                        onStartLiveActivity: { if currentPrayer == window.prayer { onStartLiveActivity(window.prayer) } }
                    )
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private var selectedCalculationMethod: PrayerCalculationMethod {
        PrayerCalculationMethod(rawValue: calculationMethod) ?? .defaultMethod
    }
}

private struct PrayerSummaryHeader: View {
    let currentPrayer: Prayer?
    let currentWindow: PrayerTimeWindow?
    let nextWindow: PrayerTimeWindow?
    let locationName: String
    let isLoadingCurrentCity: Bool
    let calculationMethodName: String
    let timeZoneName: String
    let date: Date
    let timeZone: TimeZone
    let onUseCurrentCity: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Label(locationName, systemImage: "location.fill")
                        .font(.headline)
                    Text("\(calculationMethodName) • \(timeZoneName)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(PrayerTimeDisplayFormatter.time(date, in: timeZone))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(currentPrayerText)
                    .font(.title2.weight(.semibold))
                Text(nextPrayerText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Button(action: onUseCurrentCity) {
                if isLoadingCurrentCity {
                    HStack(spacing: 8) {
                        ProgressView()
                            .controlSize(.small)
                        Text("Finding Current City")
                    }
                } else {
                    Label("Use Current City", systemImage: "location")
                }
            }
            .font(.subheadline.weight(.semibold))
            .buttonStyle(.bordered)
            .disabled(isLoadingCurrentCity)
            .accessibilityHint("Updates prayer times using your current city.")
        }
    }

    private var currentPrayerText: String {
        if let currentPrayer {
            return "It is time for \(currentPrayer.title)"
        }

        return "Between prayer times"
    }

    private var nextPrayerText: String {
        if let currentWindow {
            return PrayerTimeRemainingFormatter.endingText(from: date, to: currentWindow.endTime)
        }

        guard let nextWindow else {
            return "Next prayer schedule starts tomorrow."
        }

        return "Next: \(nextWindow.prayer.title) at \(PrayerTimeDisplayFormatter.time(nextWindow.startTime, in: timeZone))"
    }
}

private struct PrayerTimeRow: View {
    let date: Date
    let window: PrayerTimeWindow
    let isCurrentPrayer: Bool
    let currentPrayerEndTime: Date?
    let timeZone: TimeZone
    let notificationsEnabled: Bool
    let onToggleNotification: () -> Void
    let onStartLiveActivity: () -> Void

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: window.prayer.systemImage)
                .font(.title3)
                .foregroundStyle(isCurrentPrayer ? Color.green : Color.accentColor)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text(window.prayer.title)
                        .font(.headline)

                    if isCurrentPrayer {
                        Text("Now")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(.green, in: Capsule())
                    }
                  
                }

                Text(timingText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 12)

            VStack(alignment: .trailing, spacing: 8) {
                Text(PrayerTimeDisplayFormatter.time(window.startTime, in: timeZone))
                    .font(.headline.monospacedDigit())

                Button(action: onToggleNotification) {
                    Label(
                        notificationsEnabled ? "Disable \(window.prayer.title) notifications" : "Enable \(window.prayer.title) notifications",
                        systemImage: notificationsEnabled ? "bell.fill" : "bell"
                    )
                    .labelStyle(.iconOnly)
                    .font(.body)
                }
                .buttonStyle(.borderless)
                .foregroundStyle(notificationsEnabled ? Color.accentColor : Color.secondary)

                if isCurrentPrayer {
                    Button(action: onStartLiveActivity) {
                        Label("Start Live Activity", systemImage: "livephoto")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    .tint(.green)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var timingText: String {
        if let currentPrayerEndTime {
            return PrayerTimeRemainingFormatter.endingText(from: date, to: currentPrayerEndTime)
        }

        return "Ends at \(PrayerTimeDisplayFormatter.time(window.endTime, in: timeZone))"
    }
}

private enum PrayerTimeDisplayFormatter {
    static func time(_ date: Date, in timeZone: TimeZone) -> String {
        var formatStyle = Date.FormatStyle(date: .omitted, time: .shortened)
        formatStyle.timeZone = timeZone

        return date.formatted(formatStyle)
    }
}

private enum PrayerTimeRemainingFormatter {
    static func endingText(from date: Date, to endTime: Date) -> String {
        let totalMinutes = max(0, Int(ceil(endTime.timeIntervalSince(date) / 60.0)))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        let minuteText = minutes < 10 ? "0\(minutes)" : "\(minutes)"

        return "Ending in \(hours)h \(minuteText) min"
    }
}

private struct PrayerSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var calculationMethodRawValue: String
    @Binding var highLatitudeAdjustmentRawValue: String
    @Binding var notificationSoundRawValue: String
    @Binding var latitude: Double
    @Binding var longitude: Double
    @Binding var locationName: String
    @Binding var selectedCityTimeZoneIdentifier: String
    @Binding var usesSelectedCityTimeZone: Bool
    let citySearchResults: [PrayerCitySearchResult]
    let isSearchingCity: Bool
    let citySearchErrorMessage: String?
    let onSearchCities: (String) -> Void
    let onClearCitySearch: () -> Void

    @State private var citySearchText: String
    @State private var draftLocationName: String
    @State private var draftLatitude: Double
    @State private var draftLongitude: Double
    @State private var draftTimeZoneIdentifier: String

    init(
        calculationMethodRawValue: Binding<String>,
        highLatitudeAdjustmentRawValue: Binding<String>,
        notificationSoundRawValue: Binding<String>,
        latitude: Binding<Double>,
        longitude: Binding<Double>,
        locationName: Binding<String>,
        selectedCityTimeZoneIdentifier: Binding<String>,
        usesSelectedCityTimeZone: Binding<Bool>,
        citySearchResults: [PrayerCitySearchResult],
        isSearchingCity: Bool,
        citySearchErrorMessage: String?,
        onSearchCities: @escaping (String) -> Void,
        onClearCitySearch: @escaping () -> Void
    ) {
        self._calculationMethodRawValue = calculationMethodRawValue
        self._highLatitudeAdjustmentRawValue = highLatitudeAdjustmentRawValue
        self._notificationSoundRawValue = notificationSoundRawValue
        self._latitude = latitude
        self._longitude = longitude
        self._locationName = locationName
        self._selectedCityTimeZoneIdentifier = selectedCityTimeZoneIdentifier
        self._usesSelectedCityTimeZone = usesSelectedCityTimeZone
        self.citySearchResults = citySearchResults
        self.isSearchingCity = isSearchingCity
        self.citySearchErrorMessage = citySearchErrorMessage
        self.onSearchCities = onSearchCities
        self.onClearCitySearch = onClearCitySearch
        self._citySearchText = State(initialValue: "")
        self._draftLocationName = State(initialValue: locationName.wrappedValue)
        self._draftLatitude = State(initialValue: latitude.wrappedValue)
        self._draftLongitude = State(initialValue: longitude.wrappedValue)
        self._draftTimeZoneIdentifier = State(initialValue: selectedCityTimeZoneIdentifier.wrappedValue)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Prayer Times") {
                    Picker("Calculation Method", selection: $calculationMethodRawValue) {
                        ForEach(PrayerCalculationMethod.allCases) { method in
                            Text(method.displayName).tag(method.rawValue)
                        }
                    }

                    Toggle("Use City Time Zone", isOn: $usesSelectedCityTimeZone)
                        .disabled(draftSelectedCityTimeZone == nil)

                    LabeledContent("Time Zone") {
                        Text(draftTimeZoneName)
                            .foregroundStyle(.secondary)
                    }
                }

                Section("Notifications") {
                    Picker("Sound", selection: $notificationSoundRawValue) {
                        ForEach(PrayerNotificationSound.allCases) { sound in
                            Text(sound.title).tag(sound.rawValue)
                        }
                    }
                }

                Section("Advanced") {
                    Picker("High Latitude Rule", selection: $highLatitudeAdjustmentRawValue) {
                        ForEach(HighLatitudeAdjustmentMethod.allCases) { method in
                            Text(method.displayName).tag(method.rawValue)
                        }
                    }
                }

                Section {
                    TextField("Search City", text: $citySearchText)
                        .textInputAutocapitalization(.words)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .onSubmit(searchCity)

                    Button(action: searchCity) {
                        if isSearchingCity {
                            HStack(spacing: 8) {
                                ProgressView()
                                    .controlSize(.small)
                                Text("Searching")
                            }
                        } else {
                            Label("Find City", systemImage: "magnifyingglass")
                        }
                    }
                    .disabled(isCitySearchDisabled)

                    if let citySearchErrorMessage {
                        Text(citySearchErrorMessage)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }

                    ForEach(citySearchResults) { result in
                        Button {
                            applyCitySearchResult(result)
                        } label: {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(result.title)
                                        .font(.body)
                                    if !result.subtitle.isEmpty {
                                        Text(result.subtitle)
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                }

                                Spacer()

                                Image(systemName: "location")
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }

                    TextField("Name", text: $draftLocationName)
                    LabeledContent("Latitude") {
                        TextField("Latitude", value: $draftLatitude, format: .number.precision(.fractionLength(4)))
                            .keyboardType(.numbersAndPunctuation)
                            .multilineTextAlignment(.trailing)
                    }
                    LabeledContent("Longitude") {
                        TextField("Longitude", value: $draftLongitude, format: .number.precision(.fractionLength(4)))
                            .keyboardType(.numbersAndPunctuation)
                            .multilineTextAlignment(.trailing)
                    }

                    Button("Use Makkah") {
                        draftLocationName = "Makkah"
                        draftLatitude = 21.4225
                        draftLongitude = 39.8262
                        draftTimeZoneIdentifier = "Asia/Riyadh"
                    }
                } header: {
                    Text("Location")
                } footer: {
                    Text("City search updates the draft coordinates. Current-location lookup still needs the app's location usage description before it can request permission.")
                }
            }
            .navigationTitle("Prayer Settings")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        onClearCitySearch()
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        saveLocation()
                        onClearCitySearch()
                        dismiss()
                    }
                }
            }
        }
    }

    private var isCitySearchDisabled: Bool {
        citySearchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSearchingCity
    }

    private func searchCity() {
        guard !isCitySearchDisabled else {
            return
        }

        onSearchCities(citySearchText)
    }

    private func applyCitySearchResult(_ result: PrayerCitySearchResult) {
        citySearchText = result.title
        draftLocationName = result.title
        draftLatitude = result.latitude
        draftLongitude = result.longitude
        draftTimeZoneIdentifier = result.timeZoneIdentifier ?? ""
        onClearCitySearch()
    }

    private func saveLocation() {
        locationName = draftLocationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Custom Location" : draftLocationName
        latitude = min(max(draftLatitude, -90.0), 90.0)
        longitude = min(max(draftLongitude, -180.0), 180.0)
        selectedCityTimeZoneIdentifier = draftTimeZoneIdentifier
        if draftSelectedCityTimeZone == nil {
            usesSelectedCityTimeZone = false
        }
    }

    private var draftSelectedCityTimeZone: TimeZone? {
        TimeZone(identifier: draftTimeZoneIdentifier)
    }

    private var draftTimeZoneName: String {
        guard let draftSelectedCityTimeZone else {
            return "Select a city"
        }

        return draftSelectedCityTimeZone.localizedName(for: .shortGeneric, locale: .current) ?? draftSelectedCityTimeZone.identifier
    }
}

#Preview {
    PrayerTimesView()
}
