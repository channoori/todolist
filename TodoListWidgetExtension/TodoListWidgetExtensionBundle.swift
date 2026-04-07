//
//  TodoListWidgetExtensionBundle.swift
//  TodoListWidgetExtension
//
//  Created by 박찬누리 on 4/7/26.
//

import WidgetKit
import SwiftUI

@main
struct TodoListWidgetExtensionBundle: WidgetBundle {
    var body: some Widget {
        TodoListWidgetExtension()
        if #available(iOS 16.2, *) {
            TodoListWidgetExtensionLiveActivity()
        }
        if #available(iOS 18.0, *) {
            TodoListWidgetExtensionControl()
        }
    }
}
