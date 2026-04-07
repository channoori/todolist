import Foundation

final class TodoRepository: TodoRepositoryProtocol {
    private let dataSource: TodoLocalDataSource

    init(dataSource: TodoLocalDataSource = TodoLocalDataSource()) {
        self.dataSource = dataSource
    }

    func fetchAll() -> [TodoItem] { dataSource.fetchAll() }
    func save(_ items: [TodoItem]) { dataSource.save(items) }
}
