//
//  SmallWidgetView.swift
//  TodoListWidgetExtension
//

import SwiftUI
import WidgetKit

struct SmallWidgetView: View {
    let entry: TodoEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 헤더
            HStack(spacing: 4) {
                Image(systemName: "checklist")
                    .font(.system(size: 12))
                    .foregroundColor(Color.secondary)
                Text("할 일 목록")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color.secondary)
            }

            Spacer(minLength: 8)

            if entry.incompleteTodos.isEmpty {
                EmptyStateView(isCompact: true)
            } else {
                // 미완료 개수
                Text("\(entry.incompleteTodos.count)")
                    .font(.system(size: 34, weight: .bold))
                    .foregroundColor(Color.primary)
                Text("미완료 할 일")
                    .font(.system(size: 12))
                    .foregroundColor(Color.secondary)

                Spacer(minLength: 12)

                // 최대 2개 표시
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(entry.incompleteTodos.prefix(2))) { item in
                        TodoItemRowView(item: item)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(URL(string: "todolistapp://main"))
    }
}
