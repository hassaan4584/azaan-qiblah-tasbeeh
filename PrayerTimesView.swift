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
                    onUseCurrentCity: viewModel.useCurrentCity,
                    onToggleNotification: viewModel.toggleNotification(for:)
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
                    notificationSoundRawValue: $viewModel.notificationSoundRawValue,
                    latitude: $viewModel.latitude,
                    longitude: $viewModel.longitude,
                    locationName: $viewModel.locationName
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
    let onUseCurrentCity: () -> Void
    let onToggleNotification: (Prayer) -> Void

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
                    date: date,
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
                        notificationsEnabled: enabledNotifications.contains(window.prayer),
                        onToggleNotification: { onToggleNotification(window.prayer) }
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
    let date: Date
    let onUseCurrentCity: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Label(locationName, systemImage: "location.fill")
                        .font(.headline)
                    Text(calculationMethodName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text(date, style: .time)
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

        return "Next: \(nextWindow.prayer.title) at \(nextWindow.startTime.formatted(date: .omitted, time: .shortened))"
    }
}

private struct PrayerTimeRow: View {
    let date: Date
    let window: PrayerTimeWindow
    let isCurrentPrayer: Bool
    let currentPrayerEndTime: Date?
    let notificationsEnabled: Bool
    let onToggleNotification: () -> Void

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
                Text(window.startTime.formatted(date: .omitted, time: .shortened))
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
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var timingText: String {
        if let currentPrayerEndTime {
            return PrayerTimeRemainingFormatter.endingText(from: date, to: currentPrayerEndTime)
        }

        return "Ends at \(window.endTime.formatted(date: .omitted, time: .shortened))"
    }
}

private enum PrayerTimeRemainingFormatter {
    static func endingText(from date: Date, to endTime: Date) -> String {
        let totalMinutes = max(0, Int(ceil(endTime.timeIntervalSince(date) / 60.0)))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        let minuteText = minutes < 10 ? "0\(minutes)" : "\(minutes)"

        return "Ending in \(hours)h \(minuteText)min"
    }
}

private struct PrayerSettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var calculationMethodRawValue: String
    @Binding var notificationSoundRawValue: String
    @Binding var latitude: Double
    @Binding var longitude: Double
    @Binding var locationName: String

    @State private var draftLocationName: String
    @State private var draftLatitude: Double
    @State private var draftLongitude: Double

    init(
        calculationMethodRawValue: Binding<String>,
        notificationSoundRawValue: Binding<String>,
        latitude: Binding<Double>,
        longitude: Binding<Double>,
        locationName: Binding<String>
    ) {
        self._calculationMethodRawValue = calculationMethodRawValue
        self._notificationSoundRawValue = notificationSoundRawValue
        self._latitude = latitude
        self._longitude = longitude
        self._locationName = locationName
        self._draftLocationName = State(initialValue: locationName.wrappedValue)
        self._draftLatitude = State(initialValue: latitude.wrappedValue)
        self._draftLongitude = State(initialValue: longitude.wrappedValue)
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
                }

                Section("Notifications") {
                    Picker("Sound", selection: $notificationSoundRawValue) {
                        ForEach(PrayerNotificationSound.allCases) { sound in
                            Text(sound.title).tag(sound.rawValue)
                        }
                    }
                }

                Section {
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
                    }
                } header: {
                    Text("Location")
                } footer: {
                    Text("Current-location lookup needs the app's location usage description to be added in Xcode before it can safely request permission.")
                }
            }
            .navigationTitle("Prayer Settings")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        saveLocation()
                        dismiss()
                    }
                }
            }
        }
    }

    private func saveLocation() {
        locationName = draftLocationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Custom Location" : draftLocationName
        latitude = min(max(draftLatitude, -90.0), 90.0)
        longitude = min(max(draftLongitude, -180.0), 180.0)
    }
}

#Preview {
    PrayerTimesView()
}
