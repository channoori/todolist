//
//  TodoListWidgetExtension.swift
//  TodoListWidgetExtension
//

import WidgetKit
import SwiftUI

// MARK: - TimelineEntry

struct TodoEntry: TimelineEntry {
    let date: Date
    let incompleteTodos: [TodoItem]
    let completedCount: Int
}

// MARK: - TimelineProvider

struct TodoTimelineProvider: TimelineProvider {

    private static let appGroupSuiteName = "group.com.channooripark.TodoListApp"
    private static let key = "todo_items"

    // MARK: Placeholder

    func placeholder(in context: Context) -> TodoEntry {
        let sampleItems = [
            TodoItem(id: UUID(), title: "회의 준비하기", isCompleted: false),
            TodoItem(id: UUID(), title: "점심 약속 확인", isCompleted: false)
        ]
        return TodoEntry(date: Date(), incompleteTodos: sampleItems, completedCount: 2)
    }

    // MARK: Snapshot

    func getSnapshot(in context: Context, completion: @escaping (TodoEntry) -> Void) {
        let entry = loadEntry()
        completion(entry)
    }

    // MARK: Timeline

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodoEntry>) -> Void) {
        let entry = loadEntry()
        // 30분마다 리프레시
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        let timeline = Timeline(entries: [entry], policy: .after(nextRefresh))
        completion(timeline)
    }

    // MARK: - Private

    private func loadEntry() -> TodoEntry {
        let defaults = UserDefaults(suiteName: Self.appGroupSuiteName)
        #if DEBUG
        print("[Widget] App Group 접근: \(defaults != nil)")
        print("[Widget] 저장된 데이터: \(defaults?.data(forKey: Self.key)?.count ?? 0) bytes")
        #endif
        guard let defaults = defaults,
              let data = defaults.data(forKey: Self.key),
              let allItems = try? JSONDecoder().decode([TodoItem].self, from: data) else {
            #if DEBUG
            print("[Widget] 데이터 로드 실패 — 빈 엔트리 반환")
            #endif
            return TodoEntry(date: Date(), incompleteTodos: [], completedCount: 0)
        }
        #if DEBUG
        print("[Widget] 디코딩된 항목 수: \(allItems.count)")
        #endif

        // 생성일 역순 정렬 (최신 먼저)
        let incompleteTodos = allItems
            .filter { !$0.isCompleted }
            .sorted { $0.createdAt > $1.createdAt }

        let completedCount = allItems.filter { $0.isCompleted }.count

        return TodoEntry(date: Date(), incompleteTodos: incompleteTodos, completedCount: completedCount)
    }
}

// MARK: - EntryView

struct TodoListWidgetExtensionEntryView: View {
    var entry: TodoEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        default:
            MediumWidgetView(entry: entry)
        }
    }
}

// MARK: - Widget

struct TodoListWidgetExtension: Widget {
    let kind: String = "TodoListWidgetExtension"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TodoTimelineProvider()) { entry in
            if #available(iOS 17.0, *) {
                TodoListWidgetExtensionEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                TodoListWidgetExtensionEntryView(entry: entry)
                    .padding()
                    .background()
            }
        }
        .configurationDisplayName("할 일 목록")
        .description("미완료 할 일을 한눈에 확인하세요.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// MARK: - Preview

@available(iOS 17.0, *)
#Preview(as: .systemSmall) {
    TodoListWidgetExtension()
} timeline: {
    TodoEntry(
        date: .now,
        incompleteTodos: [
            TodoItem(id: UUID(), title: "회의 준비하기", isCompleted: false),
            TodoItem(id: UUID(), title: "점심 약속 확인", isCompleted: false)
        ],
        completedCount: 2
    )
}

@available(iOS 17.0, *)
#Preview(as: .systemMedium) {
    TodoListWidgetExtension()
} timeline: {
    TodoEntry(
        date: .now,
        incompleteTodos: [
            TodoItem(id: UUID(), title: "회의 준비하기", isCompleted: false),
            TodoItem(id: UUID(), title: "점심 약속 확인", isCompleted: false),
            TodoItem(id: UUID(), title: "보고서 작성", isCompleted: false),
            TodoItem(id: UUID(), title: "이메일 답장", isCompleted: false)
        ],
        completedCount: 2
    )
}
