//
//  PrayerActivityAttributes.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 25.05.26.
//

import ActivityKit
import Foundation

struct PrayerActivityAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        let startTime: Date
        let endTime: Date
        let generatedAt: Date
    }

    let scheduleID: String
    let prayerID: String
    let prayerTitle: String
    let locationName: String
    let systemImageName: String
}
