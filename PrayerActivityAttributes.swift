//
//  PrayerActivityAttributes.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 29.09.26.
//

import ActivityKit
import Foundation

struct PrayerActivityAttributes: ActivityAttributes {
  public struct ContentState: Codable, Hashable {
    let prayerTitle: String
    let startTime: Date
    let endTime: Date
  }
  
  let prayerTitle: String
  let locationName: String
}
