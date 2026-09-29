//
//  PrayerLiveActivityWidget.swift
//  AzaanQiblaTasbeeh
//
//  Created by Hassaan Fayyaz Ahmed on 29.09.26.
//

import ActivityKit
import WidgetKit
import SwiftUI

@main
struct PrayerLiveActivityWidget: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: PrayerActivityAttributes.self) { context in
      // Lock screen / Dynamic Island view
      VStack(alignment: .leading, spacing: 12) {
        HStack {
          Text(context.attributes.prayerTitle)
            .font(.headline)
          Spacer()
          Text(context.attributes.locationName)
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        
        VStack(spacing: 8) {
          ProgressView(
            timerInterval: context.state.startTime...context.state.endTime,
            countsDown: false
          ){} currentValueLabel: {}
          .tint(.green)
          
          HStack {
            Text(timerInterval: context.state.startTime...context.state.endTime, countsDown: true)
              .monospacedDigit()
            Spacer()
            Text("Ends: \(context.state.endTime.formatted(date: .omitted, time: .shortened))")
          }
          .font(.subheadline)
        }
      }
      .padding()
    } dynamicIsland: { context in
      // Dynamic Island views
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          Image(systemName: "moon.stars")
        }
        DynamicIslandExpandedRegion(.trailing) {
          Text(context.state.endTime.formatted(date: .omitted, time: .shortened))
        }
        DynamicIslandExpandedRegion(.center) {
          Text(context.attributes.prayerTitle)
        }
        DynamicIslandExpandedRegion(.bottom) {
          VStack(spacing: 8) {
            ProgressView(
              timerInterval: context.state.startTime...context.state.endTime,
              countsDown: false
            )
            .tint(.green)
            
            HStack {
              Text(timerInterval: context.state.startTime...context.state.endTime, countsDown: true)
                .monospacedDigit()
              Spacer()
              Text(context.attributes.locationName)
            }
            .font(.caption)
            .foregroundStyle(.secondary)
          }
          .padding(.top, 8)
        }
      } compactLeading: {
        Image(systemName: "moon.stars")
      } compactTrailing: {
        Text(context.attributes.prayerTitle)
      } minimal: {
        Image(systemName: "moon.stars")
      }
    }
  }
}
