//
//  PrayerActivityManager.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 29.09.26.
//

import ActivityKit
import Foundation

@MainActor
class PrayerActivityManager {
  static let shared = PrayerActivityManager()
  
  func startActivity(for prayer: Prayer, window: PrayerTimeWindow, locationName: String) async {
    guard #available(iOS 16.1, *) else { return }
    
    let attributes = PrayerActivityAttributes(
      prayerTitle: prayer.title,
      locationName: locationName
    )
    
    let initialState = PrayerActivityAttributes.ContentState(
      prayerTitle: prayer.title,
      startTime: window.startTime,
      endTime: window.endTime
    )
    
    let content = ActivityContent(
      state: initialState,
      staleDate: window.endTime
    )
    
    do {
      let activity = try Activity<PrayerActivityAttributes>.request(
        attributes: attributes,
        content: content,
        pushType: nil
      )
      print("✅ Live Activity started: \(activity.id)")
    } catch {
      print("❌ Failed to start activity: \(error)")
    }
  }
  
  func endAllActivities() async {
    guard #available(iOS 16.1, *) else { return }
    
    for activity in Activity<PrayerActivityAttributes>.activities {
      await activity.end(dismissalPolicy: .immediate)
    }
  }
}
