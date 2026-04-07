import Foundation

protocol TodoRepositoryProtocol {
    func fetchAll() -> [TodoItem]
    func save(_ items: [TodoItem])
}
