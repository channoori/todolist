import XCTest
@testable import TodoListApp

final class TodoUseCaseTests: XCTestCase {

    var sut: TodoUseCase!
    var mockRepository: MockTodoRepository!

    override func setUp() {
        super.setUp()
        mockRepository = MockTodoRepository()
        sut = TodoUseCase(repository: mockRepository)
    }

    override func tearDown() {
        sut = nil
        mockRepository = nil
        super.tearDown()
    }

    // MARK: - fetchTodos

    func test_fetchTodos_returnsRepositoryItems() {
        // Given
        let item1 = TodoItem(title: "할 일 1")
        let item2 = TodoItem(title: "할 일 2")
        mockRepository.storedItems = [item1, item2]

        // When
        let result = sut.fetchTodos()

        // Then
        XCTAssertEqual(result.count, 2)
        XCTAssertEqual(result[0].title, "할 일 1")
        XCTAssertEqual(result[1].title, "할 일 2")
    }

    func test_fetchTodos_emptyRepository_returnsEmpty() {
        // Given
        mockRepository.storedItems = []

        // When
        let result = sut.fetchTodos()

        // Then
        XCTAssertTrue(result.isEmpty)
    }

    // MARK: - addTodo

    func test_addTodo_addsItemAtFront() {
        // Given
        _ = sut.fetchTodos() // items 초기화
        let title = "새 할 일"

        // When
        sut.addTodo(title: title)
        let result = sut.fetchTodos()

        // Then
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].title, title)
    }

    func test_addTodo_emptyTitle_doesNotAdd() {
        // Given
        _ = sut.fetchTodos()

        // When
        sut.addTodo(title: "")

        // Then
        XCTAssertEqual(mockRepository.saveCallCount, 0)
        XCTAssertEqual(sut.fetchTodos().count, 0)
    }

    func test_addTodo_whitespaceOnlyTitle_doesNotAdd() {
        // Given
        _ = sut.fetchTodos()

        // When
        sut.addTodo(title: "   ")

        // Then
        XCTAssertEqual(mockRepository.saveCallCount, 0)
    }

    func test_addTodo_trimsTitleWhitespace() {
        // Given
        _ = sut.fetchTodos()

        // When
        sut.addTodo(title: "  할 일  ")
        let result = sut.fetchTodos()

        // Then
        XCTAssertEqual(result[0].title, "할 일")
    }

    func test_addTodo_callsSave() {
        // Given
        _ = sut.fetchTodos()

        // When
        sut.addTodo(title: "테스트")

        // Then
        XCTAssertEqual(mockRepository.saveCallCount, 1)
    }

    func test_addTodo_multipleItems_insertedAtFront() {
        // Given
        _ = sut.fetchTodos()
        sut.addTodo(title: "첫 번째")
        sut.addTodo(title: "두 번째")

        // When
        let result = sut.fetchTodos()

        // Then
        XCTAssertEqual(result[0].title, "두 번째")
        XCTAssertEqual(result[1].title, "첫 번째")
    }

    // MARK: - toggleTodo

    func test_toggleTodo_changesCompletionState() {
        // Given
        _ = sut.fetchTodos()
        sut.addTodo(title: "토글 테스트")
        let beforeItems = sut.fetchTodos()
        XCTAssertFalse(beforeItems[0].isCompleted)

        // When
        sut.toggleTodo(at: 0)
        let afterItems = sut.fetchTodos()

        // Then
        XCTAssertTrue(afterItems[0].isCompleted)
    }

    func test_toggleTodo_togglesBackToFalse() {
        // Given
        _ = sut.fetchTodos()
        sut.addTodo(title: "토글 테스트")
        sut.toggleTodo(at: 0) // true로

        // When
        sut.toggleTodo(at: 0) // false로

        // Then
        let result = sut.fetchTodos()
        XCTAssertFalse(result[0].isCompleted)
    }

    func test_toggleTodo_invalidIndex_doesNothing() {
        // Given
        _ = sut.fetchTodos()
        sut.addTodo(title: "테스트")
        let saveCountBefore = mockRepository.saveCallCount

        // When
        sut.toggleTodo(at: 99)
        sut.toggleTodo(at: -1)

        // Then
        XCTAssertEqual(mockRepository.saveCallCount, saveCountBefore)
    }

    // MARK: - deleteTodo

    func test_deleteTodo_removesItem() {
        // Given
        _ = sut.fetchTodos()
        sut.addTodo(title: "삭제할 항목")
        sut.addTodo(title: "남길 항목")

        // When
        sut.deleteTodo(at: 0)
        let result = sut.fetchTodos()

        // Then
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result[0].title, "삭제할 항목")
    }

    func test_deleteTodo_invalidIndex_doesNothing() {
        // Given
        _ = sut.fetchTodos()
        sut.addTodo(title: "테스트")
        let saveCountBefore = mockRepository.saveCallCount

        // When
        sut.deleteTodo(at: 99)
        sut.deleteTodo(at: -1)

        // Then
        XCTAssertEqual(mockRepository.saveCallCount, saveCountBefore)
    }

    func test_deleteTodo_callsSave() {
        // Given
        _ = sut.fetchTodos()
        sut.addTodo(title: "테스트")
        let saveCountBefore = mockRepository.saveCallCount

        // When
        sut.deleteTodo(at: 0)

        // Then
        XCTAssertGreaterThan(mockRepository.saveCallCount, saveCountBefore)
    }
}
