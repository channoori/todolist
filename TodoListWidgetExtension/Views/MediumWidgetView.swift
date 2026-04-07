//
//  MediumWidgetView.swift
//  TodoListWidgetExtension
//

import SwiftUI
import WidgetKit

struct MediumWidgetView: View {
    let entry: TodoEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // 헤더
            HStack {
                Image(systemName: "checklist")
                    .font(.system(size: 14))
                    .foregroundColor(Color.primary)
                Text("할 일 목록")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.primary)
                Spacer()
                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 10))
                        .foregroundColor(Color.green)
                    Text("\(entry.completedCount)개 완료")
                        .font(.system(size: 12))
                        .foregroundColor(Color.secondary)
                }
            }

            Divider()
                .padding(.vertical, 6)

            if entry.incompleteTodos.isEmpty {
                EmptyStateView(isCompact: false)
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(entry.incompleteTodos.prefix(4))) { item in
                        TodoItemRowView(item: item)
                    }
                    // 4개 초과 시 나머지 개수 표시
                    if entry.incompleteTodos.count > 4 {
                        HStack {
                            Spacer()
                            Text("+\(entry.incompleteTodos.count - 4)개 더")
                                .font(.system(size: 12))
                                .foregroundColor(Color.secondary)
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .widgetURL(URL(string: "todolistapp://main"))
    }
}
