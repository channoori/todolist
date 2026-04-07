import Foundation

final class TodoListViewModel {
    private let useCase: TodoUseCaseProtocol
    private(set) var items: [TodoItem] = []
    var onItemsChanged: (() -> Void)?

    init(useCase: TodoUseCaseProtocol) {
        self.useCase = useCase
    }

    func fetchTodos() {
        items = useCase.fetchTodos()
        notifyChange()
    }

    func addTodo(title: String) {
        useCase.addTodo(title: title)
        items = useCase.fetchTodos()
        notifyChange()
    }

    func toggleTodo(at index: Int) {
        useCase.toggleTodo(at: index)
        items = useCase.fetchTodos()
        notifyChange()
    }

    func deleteTodo(at index: Int) {
        useCase.deleteTodo(at: index)
        items = useCase.fetchTodos()
        notifyChange()
    }

    private func notifyChange() {
        DispatchQueue.main.async { [weak self] in
            self?.onItemsChanged?()
        }
    }
}
