import Foundation

protocol TodoUseCaseProtocol {
    func fetchTodos() -> [TodoItem]
    func addTodo(title: String)
    func toggleTodo(at index: Int)
    func deleteTodo(at index: Int)
}
