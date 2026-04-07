import XCTest
@testable import TodoListApp

final class TodoRepositoryTests: XCTestCase {

    var sut: TodoRepository!
    private let testKey = "todo_items"
    private let migrationFlagKey = "migration_to_app_group_completed"

    // App Group UserDefaults (TodoLocalDataSource와 동일한 Suite Name)
    private var appGroupDefaults: UserDefaults? {
        UserDefaults(suiteName: TodoLocalDataSource.appGroupSuiteName)
    }

    override func setUp() {
        super.setUp()
        // 테스트 전 UserDefaults 초기화 (App Group + standard 모두 정리)
        appGroupDefaults?.removeObject(forKey: testKey)
        appGroupDefaults?.removeObject(forKey: migrationFlagKey)
        UserDefaults.standard.removeObject(forKey: testKey)
        let dataSource = TodoLocalDataSource()
        sut = TodoRepository(dataSource: dataSource)
    }

    override func tearDown() {
        // 테스트 후 UserDefaults 초기화
        appGroupDefaults?.removeObject(forKey: testKey)
        appGroupDefaults?.removeObject(forKey: migrationFlagKey)
        UserDefaults.standard.removeObject(forKey: testKey)
        sut = nil
        super.tearDown()
    }

    // MARK: - fetchAll

    func test_fetchAll_emptyStorage_returnsEmpty() {
        // When
        let result = sut.fetchAll()

        // Then
        XCTAssertTrue(result.isEmpty)
    }

    func test_fetchAll_afterSave_returnsItems() {
        // Given
        let item1 = TodoItem(title: "항목 1")
        let item2 = TodoItem(title: "항목 2")
        sut.save([item1, item2])

        // When
        let result = sut.fetchAll()

        // Then
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].title, "항목 1")
        XCTAssertEqual(result[1].title, "항목 2")
    }

    func test_fetchAll_preservesAllFields() {
        // Given
        let item = TodoItem(title: "필드 테스트")
        sut.save([item])

        // When
        let result = sut.fetchAll()

        // Then
        XCTAssertEqual(result[0].id, item.id)
        XCTAssertEqual(result[0].title, item.title)
        XCTAssertEqual(result[0].isCompleted, item.isCompleted)
        XCTAssertEqual(result[0].createdAt.timeIntervalSince1970,
                       item.createdAt.timeIntervalSince1970,
                       accuracy: 0.001)
    }

    // MARK: - save

    func test_save_persistsToAppGroupUserDefaults() {
        // Given
        let item = TodoItem(title: "영속성 테스트")

        // When
        sut.save([item])

        // Then: App Group UserDefaults에 저장되어야 함 (standard 아님)
        let data = appGroupDefaults?.data(forKey: testKey)
        XCTAssertNotNil(data, "App Group UserDefaults에 데이터가 저장되어야 함")
    }

    func test_save_overwritesPreviousItems() {
        // Given
        let item1 = TodoItem(title: "초기 항목")
        sut.save([item1])

        let item2 = TodoItem(title: "교체 항목")

        // When
        sut.save([item2])
        let result = sut.fetchAll()

        // Then
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].title, "교체 항목")
    }

    func test_save_emptyArray_clearsStorage() {
        // Given
        let item = TodoItem(title: "기존 항목")
        sut.save([item])

        // When
        sut.save([])
        let result = sut.fetchAll()

        // Then
        XCTAssertTrue(result.isEmpty)
    }

    func test_save_preservesIsCompletedState() {
        // Given
        var item = TodoItem(title: "완료 상태 테스트")
        item.isCompleted = true
        sut.save([item])

        // When
        let result = sut.fetchAll()

        // Then
        XCTAssertTrue(result[0].isCompleted)
    }
}
