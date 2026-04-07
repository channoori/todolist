//
//  TodoListWidgetExtensionLiveActivity.swift
//  TodoListWidgetExtension
//
//  Created by 박찬누리 on 4/7/26.
//

#if os(iOS)
import ActivityKit
import WidgetKit
import SwiftUI

struct TodoListWidgetExtensionAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

@available(iOS 16.2, *)
struct TodoListWidgetExtensionLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: TodoListWidgetExtensionAttributes.self) { context in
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

extension TodoListWidgetExtensionAttributes {
    fileprivate static var preview: TodoListWidgetExtensionAttributes {
        TodoListWidgetExtensionAttributes(name: "World")
    }
}

extension TodoListWidgetExtensionAttributes.ContentState {
    fileprivate static var smiley: TodoListWidgetExtensionAttributes.ContentState {
        TodoListWidgetExtensionAttributes.ContentState(emoji: "😀")
     }

     fileprivate static var starEyes: TodoListWidgetExtensionAttributes.ContentState {
         TodoListWidgetExtensionAttributes.ContentState(emoji: "🤩")
     }
}

#if DEBUG
@available(iOS 16.2, *)
struct TodoListWidgetExtensionLiveActivity_Previews: PreviewProvider {
    static var previews: some View {
        Text("LiveActivity Preview")
            .previewDisplayName("LiveActivity")
    }
}
#endif

#endif
