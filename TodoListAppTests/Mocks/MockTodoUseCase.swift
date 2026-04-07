import Foundation
@testable import TodoListApp

final class MockTodoUseCase: TodoUseCaseProtocol {
    var items: [TodoItem] = []

    var fetchCallCount = 0
    var addCallCount = 0
    var toggleCallCount = 0
    var deleteCallCount = 0

    var lastAddedTitle: String?
    var lastToggledIndex: Int?
    var lastDeletedIndex: Int?

    func fetchTodos() -> [TodoItem] {
        fetchCallCount += 1
        return items
    }

    func addTodo(title: String) {
        addCallCount += 1
        lastAddedTitle = title
        let newItem = TodoItem(title: title)
        items.insert(newItem, at: 0)
    }

    func toggleTodo(at index: Int) {
        toggleCallCount += 1
        lastToggledIndex = index
        guard index >= 0 && index < items.count else { return }
        items[index].isCompleted.toggle()
    }

    func deleteTodo(at index: Int) {
        deleteCallCount += 1
        lastDeletedIndex = index
        guard index >= 0 && index < items.count else { return }
        items.remove(at: index)
    }
}
