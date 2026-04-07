import Foundation

/// 위젯 Extension에서 사용하는 읽기 전용 데이터 소스.
/// App Group UserDefaults에서 TodoItem 배열을 로드한다.
/// 위젯은 메인 앱의 TodoLocalDataSource를 직접 참조할 수 없으므로
/// App Group UserDefaults를 통해 공유된 데이터를 읽는다.
final class TodoWidgetDataSource {

    // App Group Suite ID — TodoLocalDataSource와 동일한 값 사용
    private let suiteName: String

    /// UserDefaults에서 데이터를 읽는 데 사용되는 키
    private static let key = "todo_items"

    init(suiteName: String = "group.com.channooripark.TodoListApp") {
        self.suiteName = suiteName
    }

    /// App Group UserDefaults에서 전체 할 일 목록을 읽어 반환한다.
    /// - Returns: 저장된 TodoItem 배열. 데이터가 없거나 디코딩 실패 시 빈 배열 반환.
    func loadTodos() -> [TodoItem] {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = defaults.data(forKey: Self.key),
              let items = try? JSONDecoder().decode([TodoItem].self, from: data) else {
            return []
        }
        return items
    }
}
