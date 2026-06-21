//
//  PrayerLiveActivityManager.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 25.05.26.
//

import ActivityKit
import Foundation

@MainActor
final class PrayerLiveActivityManager {
    static let shared = PrayerLiveActivityManager()

    private static let leadTime: TimeInterval = 3_600
    private static let maxScheduledActivities = 5

    private init() {}

    func cancelPrayerActivities() async {
        guard #available(iOS 16.1, *) else {
            return
        }

        for activity in Activity<PrayerActivityAttributes>.activities {
            await activity.end(nil, dismissalPolicy: .immediate)
        }
    }

    func rescheduleActivities(
        for windows: [PrayerTimeWindow],
        locationName: String,
        now: Date = .now
    ) async {
        guard #available(iOS 16.1, *) else {
            return
        }

        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            await cancelPrayerActivities()
            return
        }

        let candidates = Self.candidates(from: windows, now: now)
        let targetIDs = Set(candidates.map(\.scheduleID))
        let activities = Activity<PrayerActivityAttributes>.activities

        for activity in activities where targetIDs.contains(activity.attributes.scheduleID) == false {
            await activity.end(nil, dismissalPolicy: .immediate)
        }

        let existingIDs = Set(activities.map { $0.attributes.scheduleID })
        for candidate in candidates where existingIDs.contains(candidate.scheduleID) == false {
            try? requestActivity(for: candidate, locationName: locationName, now: now)
        }
    }

    private func requestActivity(
        for candidate: PrayerActivityCandidate,
        locationName: String,
        now: Date
    ) throws {
        let window = candidate.window
        let attributes = PrayerActivityAttributes(
            scheduleID: candidate.scheduleID,
            prayerID: window.prayer.rawValue,
            prayerTitle: window.prayer.title,
            locationName: locationName,
            systemImageName: window.prayer.systemImage
        )
        let content = ActivityContent(
            state: PrayerActivityAttributes.ContentState(
                startTime: window.startTime,
                endTime: window.endTime,
                generatedAt: now
            ),
            staleDate: window.endTime,
            relevanceScore: 100
        )

        if candidate.activityStart <= now {
            _ = try Activity.request(
                attributes: attributes,
                content: content,
                pushType: nil
            )
            return
        }

        guard #available(iOS 26.0, *) else {
            return
        }

        let alertConfiguration = AlertConfiguration(
            title: "\(window.prayer.title) ending soon",
            body: "About 1 hour left before \(window.prayer.title) ends.",
            sound: .default
        )
        _ = try Activity.request(
            attributes: attributes,
            content: content,
            pushType: nil,
            style: .standard,
            alertConfiguration: alertConfiguration,
            start: candidate.activityStart
        )
    }

    private static func candidates(from windows: [PrayerTimeWindow], now: Date) -> [PrayerActivityCandidate] {
        windows
            .sorted { $0.startTime < $1.startTime }
            .compactMap { window -> PrayerActivityCandidate? in
                guard window.endTime > now.addingTimeInterval(30) else {
                    return nil
                }

                let preferredStart = window.endTime.addingTimeInterval(-leadTime)
                let activityStart = max(window.startTime, preferredStart)
                guard activityStart < window.endTime else {
                    return nil
                }

                return PrayerActivityCandidate(
                    scheduleID: scheduleID(for: window),
                    window: window,
                    activityStart: activityStart
                )
            }
            .prefix(maxScheduledActivities)
            .map { $0 }
    }

    private static func scheduleID(for window: PrayerTimeWindow) -> String {
        let timestamp = Int(window.endTime.timeIntervalSince1970)
        return "\(window.prayer.rawValue).\(timestamp)"
    }
}

private struct PrayerActivityCandidate {
    let scheduleID: String
    let window: PrayerTimeWindow
    let activityStart: Date
}
