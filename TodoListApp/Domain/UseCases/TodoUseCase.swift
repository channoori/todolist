import Foundation

final class TodoUseCase: TodoUseCaseProtocol {

    private let repository: TodoRepositoryProtocol
    private var items: [TodoItem] = []

    init(repository: TodoRepositoryProtocol) {
        self.repository = repository
    }

    func fetchTodos() -> [TodoItem] {
        items = repository.fetchAll()
        return items
    }

    func addTodo(title: String) {
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let newItem = TodoItem(title: trimmed)
        items.insert(newItem, at: 0)
        repository.save(items)
    }

    func toggleTodo(at index: Int) {
        guard index >= 0 && index < items.count else { return }
        items[index].isCompleted.toggle()
        repository.save(items)
    }

    func deleteTodo(at index: Int) {
        guard index >= 0 && index < items.count else { return }
        items.remove(at: index)
        repository.save(items)
    }
}
