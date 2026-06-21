//
//  PrayerLiveActivityWidget.swift
//  PrayerLiveActivityExtension
//
//  Created by Hassaan Fayyaz Ahmed on 25.05.26.
//

import ActivityKit
import SwiftUI
import WidgetKit

struct PrayerLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PrayerActivityAttributes.self) { context in
            PrayerLiveActivityLockScreenView(context: context)
                .activityBackgroundTint(Color(.systemBackground))
                .activitySystemActionForegroundColor(.accentColor)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.attributes.prayerTitle, systemImage: context.attributes.systemImageName)
                        .font(.headline)
                }

                DynamicIslandExpandedRegion(.trailing) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(context.state.endTime, style: .timer)
                            .font(.headline.monospacedDigit())
                        Text("remaining")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }

                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text(context.attributes.locationName)
                            .lineLimit(1)
                        Spacer()
                        Text(context.state.endTime, style: .time)
                            .monospacedDigit()
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                }
            } compactLeading: {
                Image(systemName: context.attributes.systemImageName)
            } compactTrailing: {
                Text(context.state.endTime, style: .timer)
                    .monospacedDigit()
            } minimal: {
                Image(systemName: context.attributes.systemImageName)
            }
            .keylineTint(.accentColor)
        }
    }
}

private struct PrayerLiveActivityLockScreenView: View {
    let context: ActivityViewContext<PrayerActivityAttributes>

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Label(context.attributes.prayerTitle, systemImage: context.attributes.systemImageName)
                    .font(.headline)

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("Ends")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text(context.state.endTime, style: .time)
                        .font(.headline.monospacedDigit())
                }
            }

            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(context.state.endTime, style: .timer)
                    .font(.title2.weight(.semibold).monospacedDigit())
                Text("remaining")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Text(context.attributes.locationName)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
        }
        .padding(.vertical, 4)
    }
}

@main
struct PrayerLiveActivityBundle: WidgetBundle {
    var body: some Widget {
        PrayerLiveActivityWidget()
    }
}
