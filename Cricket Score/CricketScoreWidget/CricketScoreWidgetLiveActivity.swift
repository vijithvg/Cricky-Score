//
//  CricketScoreWidgetLiveActivity.swift
//  CricketScoreWidget
//
//  Created by Vijith V G on 07/12/26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct CricketScoreWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct CricketScoreWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: CricketScoreWidgetAttributes.self) { context in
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

extension CricketScoreWidgetAttributes {
    fileprivate static var preview: CricketScoreWidgetAttributes {
        CricketScoreWidgetAttributes(name: "World")
    }
}

extension CricketScoreWidgetAttributes.ContentState {
    fileprivate static var smiley: CricketScoreWidgetAttributes.ContentState {
        CricketScoreWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: CricketScoreWidgetAttributes.ContentState {
         CricketScoreWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: CricketScoreWidgetAttributes.preview) {
   CricketScoreWidgetLiveActivity()
} contentStates: {
    CricketScoreWidgetAttributes.ContentState.smiley
    CricketScoreWidgetAttributes.ContentState.starEyes
}
