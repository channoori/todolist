import UIKit

final class DIContainer {
    func makeRootViewController() -> UIViewController {
        let dataSource = TodoLocalDataSource()
        let repository = TodoRepository(dataSource: dataSource)
        let useCase = TodoUseCase(repository: repository)
        let viewModel = TodoListViewModel(useCase: useCase)
        let viewController = TodoListViewController(viewModel: viewModel)
        return UINavigationController(rootViewController: viewController)
    }
}
