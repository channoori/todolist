import XCTest
@testable import TodoListApp

final class TodoListViewModelTests: XCTestCase {

    var sut: TodoListViewModel!
    var mockUseCase: MockTodoUseCase!

    override func setUp() {
        super.setUp()
        mockUseCase = MockTodoUseCase()
        sut = TodoListViewModel(useCase: mockUseCase)
    }

    override func tearDown() {
        sut = nil
        mockUseCase = nil
        super.tearDown()
    }

    // MARK: - fetchTodos

    func test_fetchTodos_updatesItems() {
        // Given
        let item1 = TodoItem(title: "항목 1")
        let item2 = TodoItem(title: "항목 2")
        mockUseCase.items = [item1, item2]

        // When
        sut.fetchTodos()

        // Then
        XCTAssertEqual(sut.items.count, 2)
        XCTAssertEqual(sut.items[0].title, "항목 1")
    }

    func test_fetchTodos_callsOnItemsChanged() {
        // Given
        let expectation = XCTestExpectation(description: "onItemsChanged 호출됨")
        sut.onItemsChanged = {
            expectation.fulfill()
        }

        // When
        sut.fetchTodos()

        // Then
        wait(for: [expectation], timeout: 1.0)
    }

    // MARK: - addTodo

    func test_addTodo_callsUseCaseAdd() {
        // When
        sut.addTodo(title: "새 항목")

        // Then
        XCTAssertEqual(mockUseCase.addCallCount, 1)
        XCTAssertEqual(mockUseCase.lastAddedTitle, "새 항목")
    }

    func test_addTodo_updatesItemsAfterAdd() {
        // When
        sut.addTodo(title: "새 항목")

        // Then
        XCTAssertEqual(sut.items.count, 1)
        XCTAssertEqual(sut.items[0].title, "새 항목")
    }

    func test_addTodo_triggersOnItemsChanged() {
        // Given
        let expectation = XCTestExpectation(description: "onItemsChanged 호출됨")
        sut.onItemsChanged = {
            expectation.fulfill()
        }

        // When
        sut.addTodo(title: "새 항목")

        // Then
        wait(for: [expectation], timeout: 1.0)
    }

    // MARK: - toggleTodo

    func test_toggleTodo_callsUseCaseToggle() {
        // Given
        mockUseCase.items = [TodoItem(title: "토글 테스트")]
        sut.fetchTodos()

        // When
        sut.toggleTodo(at: 0)

        // Then
        XCTAssertEqual(mockUseCase.toggleCallCount, 1)
        XCTAssertEqual(mockUseCase.lastToggledIndex, 0)
    }

    func test_toggleTodo_updatesItemsAfterToggle() {
        // Given
        mockUseCase.items = [TodoItem(title: "토글 테스트")]
        sut.fetchTodos()

        // When
        sut.toggleTodo(at: 0)

        // Then
        XCTAssertTrue(sut.items[0].isCompleted)
    }

    func test_toggleTodo_triggersOnItemsChanged() {
        // Given
        mockUseCase.items = [TodoItem(title: "테스트")]
        sut.fetchTodos()

        let expectation = XCTestExpectation(description: "onItemsChanged 호출됨")
        sut.onItemsChanged = {
            expectation.fulfill()
        }

        // When
        sut.toggleTodo(at: 0)

        // Then
        wait(for: [expectation], timeout: 1.0)
    }

    // MARK: - deleteTodo

    func test_deleteTodo_callsUseCaseDelete() {
        // Given
        mockUseCase.items = [TodoItem(title: "삭제 테스트")]
        sut.fetchTodos()

        // When
        sut.deleteTodo(at: 0)

        // Then
        XCTAssertEqual(mockUseCase.deleteCallCount, 1)
        XCTAssertEqual(mockUseCase.lastDeletedIndex, 0)
    }

    func test_deleteTodo_updatesItemsAfterDelete() {
        // Given
        mockUseCase.items = [TodoItem(title: "삭제 테스트")]
        sut.fetchTodos()

        // When
        sut.deleteTodo(at: 0)

        // Then
        XCTAssertTrue(sut.items.isEmpty)
    }

    func test_deleteTodo_triggersOnItemsChanged() {
        // Given
        mockUseCase.items = [TodoItem(title: "테스트")]
        sut.fetchTodos()

        let expectation = XCTestExpectation(description: "onItemsChanged 호출됨")
        sut.onItemsChanged = {
            expectation.fulfill()
        }

        // When
        sut.deleteTodo(at: 0)

        // Then
        wait(for: [expectation], timeout: 1.0)
    }

    // MARK: - 초기 상태

    func test_initialItems_isEmpty() {
        // Then
        XCTAssertTrue(sut.items.isEmpty)
    }

    func test_initialOnItemsChanged_isNil() {
        // Then
        XCTAssertNil(sut.onItemsChanged)
    }
}
