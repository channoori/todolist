import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene,
               willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        window = UIWindow(windowScene: windowScene)
        window?.rootViewController = DIContainer().makeRootViewController()
        window?.makeKeyAndVisible()

        // 앱이 실행되지 않은 상태에서 딥링크로 실행된 경우 URL 처리
        if let urlContext = connectionOptions.urlContexts.first {
            handle(url: urlContext.url)
        }
    }

    // MARK: - 딥링크 처리 (앱 실행 중 위젯 또는 외부에서 URL 수신)

    /// 앱이 실행 중인 상태에서 `todolistapp://` URL 스킴을 수신할 때 호출된다.
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
        guard let url = URLContexts.first?.url else { return }
        handle(url: url)
    }

    // MARK: - 내부 URL 핸들러

    /// `todolistapp://` 스킴의 URL을 파싱하여 적절한 화면으로 이동한다.
    /// - `todolistapp://main` → 메인 할 일 목록 화면 (현재 기본 동작)
    /// - 알 수 없는 경로 → 메인 화면으로 fallback
    private func handle(url: URL) {
        guard url.scheme == "todolistapp" else { return }

        switch url.host {
        case "main":
            // 메인 할 일 목록 화면으로 이동
            // 현재는 rootViewController가 이미 메인 화면이므로 별도 처리 불필요
            // 향후 네비게이션 스택이 깊어질 경우 popToRootViewController 호출
            navigateToMain()
        default:
            // 알 수 없는 경로 — 메인 화면으로 fallback
            navigateToMain()
        }
    }

    /// 메인 할 일 목록 화면으로 이동한다.
    /// 네비게이션 스택이 있을 경우 루트로 복귀한다.
    private func navigateToMain() {
        guard let rootViewController = window?.rootViewController else { return }

        if let navigationController = rootViewController as? UINavigationController {
            navigationController.popToRootViewController(animated: false)
        }
    }
}
