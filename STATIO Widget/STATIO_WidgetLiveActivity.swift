//
//  STATIO_WidgetLiveActivity.swift
//  STATIO Widget
//
//  Created by margarine on 6/14/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct STATIO_WidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct STATIO_WidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: STATIO_WidgetAttributes.self) { context in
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

extension STATIO_WidgetAttributes {
    fileprivate static var preview: STATIO_WidgetAttributes {
        STATIO_WidgetAttributes(name: "World")
    }
}

extension STATIO_WidgetAttributes.ContentState {
    fileprivate static var smiley: STATIO_WidgetAttributes.ContentState {
        STATIO_WidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: STATIO_WidgetAttributes.ContentState {
         STATIO_WidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: STATIO_WidgetAttributes.preview) {
   STATIO_WidgetLiveActivity()
} contentStates: {
    STATIO_WidgetAttributes.ContentState.smiley
    STATIO_WidgetAttributes.ContentState.starEyes
}
