import Foundation
import WidgetKit

// MARK: - WidgetReloader 프로토콜 (테스트 가능하도록 추상화)
protocol WidgetReloader {
    func reloadAllTimelines()
}

// MARK: - 실제 WidgetCenter 어댑터
final class WidgetCenterReloader: WidgetReloader {
    func reloadAllTimelines() {
        WidgetCenter.shared.reloadAllTimelines()
    }
}

// MARK: - TodoLocalDataSource
final class TodoLocalDataSource {
    // App Group Suite ID — 앱과 위젯에서 동일한 값을 사용해야 함
    static let appGroupSuiteName = "group.com.channooripark.TodoListApp"

    // 데이터 저장 키 — 기존 키와 동일하게 유지
    private static let key = "todo_items"

    // 마이그레이션 완료 플래그 키 (App Group UserDefaults에 저장)
    private static let migrationFlagKey = "migration_to_app_group_completed"

    // App Group UserDefaults (실패 시 standard로 fallback)
    private let sharedDefaults: UserDefaults

    // WidgetReloader 의존성 주입 (테스트 시 Mock 주입 가능)
    private let widgetReloader: WidgetReloader

    init(widgetReloader: WidgetReloader = WidgetCenterReloader()) {
        // App Group UserDefaults 초기화 — 실패 시 standard로 graceful degradation
        if let appGroupDefaults = UserDefaults(suiteName: Self.appGroupSuiteName) {
            self.sharedDefaults = appGroupDefaults
        } else {
            self.sharedDefaults = UserDefaults.standard
        }
        self.widgetReloader = widgetReloader

        // 앱 시작 시 1회성 마이그레이션 실행
        migrateIfNeeded()
    }

    // MARK: - 공개 인터페이스

    /// App Group UserDefaults에서 전체 할 일 목록을 읽어온다.
    func fetchAll() -> [TodoItem] {
        guard let data = sharedDefaults.data(forKey: Self.key),
              let items = try? JSONDecoder().decode([TodoItem].self, from: data) else {
            return []
        }
        return items
    }

    /// 할 일 목록을 App Group UserDefaults에 저장하고 위젯 타임라인을 갱신한다.
    func save(_ items: [TodoItem]) {
        if let data = try? JSONEncoder().encode(items) {
            sharedDefaults.set(data, forKey: Self.key)
            // 데이터 변경 시 위젯 타임라인 즉시 갱신
            widgetReloader.reloadAllTimelines()
        }
    }

    // MARK: - 마이그레이션 (내부)

    /// 구버전 저장소(이전 App Group, UserDefaults.standard)의 데이터를 현재 App Group으로 1회 마이그레이션한다.
    /// - 멱등성 보장: 마이그레이션 플래그가 설정되어 있으면 재실행하지 않는다.
    /// - "복사 후 삭제" 전략: 복사 성공 확인 후에만 원본에서 제거한다.
    func migrateIfNeeded() {
        // 이미 마이그레이션이 완료되었으면 스킵
        guard !sharedDefaults.bool(forKey: Self.migrationFlagKey) else { return }

        // 현재 App Group에 이미 데이터가 있으면 마이그레이션 불필요 → 플래그만 설정
        if sharedDefaults.data(forKey: Self.key) != nil {
            sharedDefaults.set(true, forKey: Self.migrationFlagKey)
            return
        }

        // 1순위: 이전 App Group suiteName에서 데이터 확인
        let legacySuiteName = "group.com.todolistapp.shared"
        if let legacyDefaults = UserDefaults(suiteName: legacySuiteName),
           let legacyData = legacyDefaults.data(forKey: Self.key) {
            sharedDefaults.set(legacyData, forKey: Self.key)
            if sharedDefaults.data(forKey: Self.key) != nil {
                legacyDefaults.removeObject(forKey: Self.key)
            }
            sharedDefaults.set(true, forKey: Self.migrationFlagKey)
            return
        }

        // 2순위: UserDefaults.standard에서 데이터 확인
        if let existingData = UserDefaults.standard.data(forKey: Self.key) {
            sharedDefaults.set(existingData, forKey: Self.key)
            if sharedDefaults.data(forKey: Self.key) != nil {
                UserDefaults.standard.removeObject(forKey: Self.key)
            }
        }

        sharedDefaults.set(true, forKey: Self.migrationFlagKey)
    }
}
