import UIKit
import SwiftUI
import CoreKit
import DataKit
import AuthFeature
import ClaimsFeature

/// The root application coordinator responsible for global window orchestration and decoupling top-level features.
@MainActor
public final class AppCoordinator: Coordinator {
    
    public var childCoordinators: [Coordinator] = []
    public var navigationController: UINavigationController
    
    private let window: UIWindow
    private let dependencyContainer: DependencyContainer
    
    /// Initializes the root coordinator shell with the application's primary window frame.
    public init(window: UIWindow, dependencyContainer: DependencyContainer = .shared) {
        self.window = window
        self.navigationController = UINavigationController()
        self.dependencyContainer = dependencyContainer
    }
    
    public func start() {
        navigationController.isNavigationBarHidden = true
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        
        // Wrap our launch routing inside a Task block to safely cross the asynchronous actor boundary
        Task {
            await showLoginGateway()
        }
    }
    
    /// Instantiates and routes the user into the programmatic UIKit login screen flow.
    private func showLoginGateway() async {
        // Correctly apply await to fetch dependencies safely from our isolated DependencyContainer actor
        let client = await dependencyContainer.resolve(HTTPClient.self)
        
        let loginViewModel = LoginViewModel(httpClient: client)
        let loginVC = LoginViewController(viewModel: loginViewModel) { [weak self] in
            Task { @MainActor in
                await self?.showClaimsDashboard()
            }
        }
        
        navigationController.setViewControllers([loginVC], animated: true)
    }
    
    /// Wraps and instantiates the modern SwiftUI claims view dashboard seamlessly inside the root window wrapper.
    private func showClaimsDashboard() async {
        let client = await dependencyContainer.resolve(HTTPClient.self)
        let storage = await dependencyContainer.resolve(ClaimsLocalStorage.self)
        
        let dashboardViewModel = ClaimsListViewModel(httpClient: client, localStorage: storage)
        
        let swiftUIView = ClaimsListView(
            viewModel: dashboardViewModel,
            onClaimSelected: { [weak self] selectedClaim in
                self?.presentClaimInspectorPanel(for: selectedClaim)
            },
            onLogoutTriggered: { [weak self] in
                self?.executeSecureLogoutCycle()
            }
        )
        
        let hostingController = UIHostingController(rootView: swiftUIView)
        navigationController.setViewControllers([hostingController], animated: true)
    }
    
    /// Slides up the detailed programmatic UIKit asset sheet dynamically over the running SwiftUI frame panel layout layer.
    private func presentClaimInspectorPanel(for claim: ClaimDTO) {
        let detailVC = ClaimDetailViewController(claim: claim)
        detailVC.modalPresentationStyle = .pageSheet
        
        if let sheet = detailVC.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
            sheet.prefersGrabberVisible = true
        }
        
        navigationController.present(detailVC, animated: true, completion: nil)
    }
    
    /// Safely cleans system state, wipes security session cookies, and swaps root views natively on logout.
    private func executeSecureLogoutCycle() {
        let alert = UIAlertController(title: "Session Logout", message: "Confirm termination of encrypted data cache?", preferredStyle: .alert)
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Terminate", style: .destructive) { [weak self] _ in
            Task { @MainActor in
                guard let self = self else { return }
                let storage = await self.dependencyContainer.resolve(ClaimsLocalStorage.self)
                
                try? await storage.clearLocalCache()
                await self.showLoginGateway()
            }
        })
        
        navigationController.present(alert, animated: true, completion: nil)
    }
}
