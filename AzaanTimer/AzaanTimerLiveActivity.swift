//
//  AzaanTimerLiveActivity.swift
//  AzaanTimer
//
//  Created by Hassaan Fayyaz Ahmed on 23.06.26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct AzaanTimerAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct AzaanTimerLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: AzaanTimerAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension AzaanTimerAttributes {
    fileprivate static var preview: AzaanTimerAttributes {
        AzaanTimerAttributes(name: "World")
    }
}

extension AzaanTimerAttributes.ContentState {
    fileprivate static var smiley: AzaanTimerAttributes.ContentState {
        AzaanTimerAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: AzaanTimerAttributes.ContentState {
         AzaanTimerAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: AzaanTimerAttributes.preview) {
   AzaanTimerLiveActivity()
} contentStates: {
    AzaanTimerAttributes.ContentState.smiley
    AzaanTimerAttributes.ContentState.starEyes
}
