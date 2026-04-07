import Foundation
@testable import TodoListApp

final class MockTodoRepository: TodoRepositoryProtocol {
    var storedItems: [TodoItem] = []
    var saveCallCount = 0
    var fetchCallCount = 0

    func fetchAll() -> [TodoItem] {
        fetchCallCount += 1
        return storedItems
    }

    func save(_ items: [TodoItem]) {
        saveCallCount += 1
        storedItems = items
    }
}
