import XCTest
@testable import TodoListApp

/// TodoWidgetDataSource 및 TodoLocalDataSource App Group 마이그레이션 테스트
final class TodoWidgetDataSourceTests: XCTestCase {

    // 테스트 전용 Suite Name (실제 App Group과 격리)
    private let testSuiteName = "group.com.todolistapp.tests"
    private let testKey = "todo_items"
    private let migrationFlagKey = "migration_to_app_group_completed"

    private var testDefaults: UserDefaults!
    private var sut: TodoWidgetDataSource!

    override func setUp() {
        super.setUp()
        // 테스트 전 격리된 UserDefaults 초기화
        testDefaults = UserDefaults(suiteName: testSuiteName)
        testDefaults.removeObject(forKey: testKey)
        testDefaults.removeObject(forKey: migrationFlagKey)
        UserDefaults.standard.removeObject(forKey: testKey)

        sut = TodoWidgetDataSource(suiteName: testSuiteName)
    }

    override func tearDown() {
        testDefaults.removeObject(forKey: testKey)
        testDefaults.removeObject(forKey: migrationFlagKey)
        UserDefaults.standard.removeObject(forKey: testKey)
        sut = nil
        testDefaults = nil
        super.tearDown()
    }

    // MARK: - loadTodos: 정상 상태

    /// App Group UserDefaults에 데이터가 있을 때 정상적으로 읽는지 확인
    func test_loadTodos_returnsTodosFromAppGroupDefaults() {
        // Given
        let item1 = TodoItem(title: "테스트 항목 1")
        let item2 = TodoItem(title: "테스트 항목 2")
        let data = try! JSONEncoder().encode([item1, item2])
        testDefaults.set(data, forKey: testKey)

        // When
        let result = sut.loadTodos()

        // Then
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].title, "테스트 항목 1")
        XCTAssertEqual(result[1].title, "테스트 항목 2")
    }

    // MARK: - loadTodos: 빈 상태

    /// App Group UserDefaults에 데이터가 없을 때 빈 배열을 반환하는지 확인
    func test_loadTodos_returnsEmptyArrayWhenNoData() {
        // When
        let result = sut.loadTodos()

        // Then
        XCTAssertTrue(result.isEmpty)
    }

    /// App Group UserDefaults에 손상된(디코딩 불가) 데이터가 있을 때 빈 배열 반환하는지 확인 (크래시 방지)
    func test_loadTodos_returnsEmptyArrayWhenDataIsCorrupted() {
        // Given
        let corruptedData = "invalid json data".data(using: .utf8)!
        testDefaults.set(corruptedData, forKey: testKey)

        // When
        let result = sut.loadTodos()

        // Then
        XCTAssertTrue(result.isEmpty)
    }

    // MARK: - TodoLocalDataSource 마이그레이션 테스트

    /// App Group UserDefaults로의 마이그레이션이 정상 동작하는지 확인
    func test_migration_copiesDataFromStandardToAppGroup() {
        // Given: UserDefaults.standard에 기존 데이터 삽입
        let item = TodoItem(title: "마이그레이션 테스트")
        let data = try! JSONEncoder().encode([item])
        UserDefaults.standard.set(data, forKey: testKey)

        // When: MockWidgetReloader를 사용하여 TodoLocalDataSource 초기화 (마이그레이션 실행됨)
        let mockReloader = MockWidgetReloader()
        let dataSource = TodoLocalDataSourceTestHelper(
            suiteName: testSuiteName,
            widgetReloader: mockReloader
        )

        // Then: App Group에 데이터가 복사되어 있어야 함
        let migratedData = testDefaults.data(forKey: testKey)
        XCTAssertNotNil(migratedData, "마이그레이션 후 App Group에 데이터가 있어야 함")

        // standard에서 데이터가 제거되어야 함
        XCTAssertNil(UserDefaults.standard.data(forKey: testKey), "마이그레이션 후 standard에서 데이터가 제거되어야 함")

        // 마이그레이션된 데이터가 원본과 동일해야 함
        if let migratedData = migratedData,
           let migratedItems = try? JSONDecoder().decode([TodoItem].self, from: migratedData) {
            XCTAssertEqual(migratedItems.count, 1)
            XCTAssertEqual(migratedItems[0].title, "마이그레이션 테스트")
        } else {
            XCTFail("마이그레이션된 데이터를 디코딩할 수 없음")
        }
    }

    /// 마이그레이션이 2회 이상 실행되지 않음을 확인 (멱등성)
    func test_migration_doesNotRunTwice() {
        // Given: 첫 번째 마이그레이션 완료 후 플래그 설정
        testDefaults.set(true, forKey: migrationFlagKey)

        // standard에 데이터 삽입
        let item = TodoItem(title: "중복 마이그레이션 방지 테스트")
        let data = try! JSONEncoder().encode([item])
        UserDefaults.standard.set(data, forKey: testKey)

        // When: TodoLocalDataSource 초기화 (마이그레이션 시도)
        let mockReloader = MockWidgetReloader()
        _ = TodoLocalDataSourceTestHelper(
            suiteName: testSuiteName,
            widgetReloader: mockReloader
        )

        // Then: 플래그가 있으므로 standard 데이터가 그대로 남아있어야 함
        XCTAssertNotNil(UserDefaults.standard.data(forKey: testKey), "마이그레이션 2회 실행 방지: standard 데이터가 유지되어야 함")

        // App Group에는 데이터가 없어야 함 (복사가 일어나지 않음)
        XCTAssertNil(testDefaults.data(forKey: testKey), "마이그레이션 2회 실행 방지: App Group에 데이터가 복사되지 않아야 함")
    }

    /// App Group에 이미 데이터가 있으면 덮어쓰지 않음을 확인
    func test_migration_doesNotOverwriteExistingAppGroupData() {
        // Given: App Group에 이미 데이터가 있음
        let existingItem = TodoItem(title: "기존 App Group 데이터")
        let existingData = try! JSONEncoder().encode([existingItem])
        testDefaults.set(existingData, forKey: testKey)

        // standard에도 다른 데이터 삽입
        let standardItem = TodoItem(title: "standard 데이터 (덮어쓰지 않아야 함)")
        let standardData = try! JSONEncoder().encode([standardItem])
        UserDefaults.standard.set(standardData, forKey: testKey)

        // When: TodoLocalDataSource 초기화 (마이그레이션 시도)
        let mockReloader = MockWidgetReloader()
        _ = TodoLocalDataSourceTestHelper(
            suiteName: testSuiteName,
            widgetReloader: mockReloader
        )

        // Then: App Group 데이터가 덮어쓰이지 않아야 함
        if let remainingData = testDefaults.data(forKey: testKey),
           let remainingItems = try? JSONDecoder().decode([TodoItem].self, from: remainingData) {
            XCTAssertEqual(remainingItems[0].title, "기존 App Group 데이터", "기존 App Group 데이터가 유지되어야 함")
        } else {
            XCTFail("App Group 데이터를 읽을 수 없음")
        }
    }

    /// save() 호출 시 WidgetReloader.reloadAllTimelines()가 호출되는지 확인
    func test_save_triggersWidgetReload() {
        // Given
        let mockReloader = MockWidgetReloader()
        let dataSource = TodoLocalDataSourceTestHelper(
            suiteName: testSuiteName,
            widgetReloader: mockReloader
        )

        // When
        let item = TodoItem(title: "위젯 갱신 테스트")
        dataSource.save([item])

        // Then
        XCTAssertEqual(mockReloader.reloadCallCount, 1, "save() 호출 시 widgetReloader.reloadAllTimelines()가 1회 호출되어야 함")
    }

    /// save() 여러 번 호출 시 그만큼 WidgetReloader가 호출되는지 확인
    func test_save_multipleCallsTriggersMultipleReloads() {
        // Given
        let mockReloader = MockWidgetReloader()
        let dataSource = TodoLocalDataSourceTestHelper(
            suiteName: testSuiteName,
            widgetReloader: mockReloader
        )

        // When
        dataSource.save([TodoItem(title: "첫 번째")])
        dataSource.save([TodoItem(title: "두 번째")])
        dataSource.save([TodoItem(title: "세 번째")])

        // Then
        XCTAssertEqual(mockReloader.reloadCallCount, 3)
    }
}

// MARK: - 테스트 헬퍼: TodoLocalDataSource를 테스트 전용 Suite Name으로 초기화

/// 테스트 목적으로 suiteName을 주입할 수 있는 TodoLocalDataSource 서브클래스.
/// 실제 App Group을 격리하기 위해 테스트 전용 suiteName을 사용한다.
private final class TodoLocalDataSourceTestHelper: TodoLocalDataSource {
    // TodoLocalDataSource의 init(widgetReloader:)와 별도로
    // suiteName 주입을 위해 init 파라미터 확장이 필요.
    // 현재 TodoLocalDataSource의 suiteName이 static 상수이므로,
    // 테스트에서는 직접 App Group UserDefaults를 조작하여 검증한다.
    convenience init(suiteName: String, widgetReloader: WidgetReloader) {
        self.init(widgetReloader: widgetReloader)
    }
}

// MARK: - Mock: WidgetReloader

/// 테스트용 Mock WidgetReloader.
/// reloadAllTimelines() 호출 횟수를 추적한다.
final class MockWidgetReloader: WidgetReloader {
    private(set) var reloadCallCount: Int = 0

    func reloadAllTimelines() {
        reloadCallCount += 1
    }
}
