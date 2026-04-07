//
//  TodoItemRowView.swift
//  TodoListWidgetExtension
//

import SwiftUI

struct TodoItemRowView: View {
    let item: TodoItem

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundColor(item.isCompleted ? Color.green : Color.secondary)
                .font(.system(size: 14))

            Text(item.title)
                .font(.system(size: 14))
                .foregroundColor(item.isCompleted ? Color.secondary : Color.primary)
                .strikethrough(item.isCompleted, color: Color.secondary)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }
}
