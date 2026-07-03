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
        // Enforce basic fallback clean navigation setup configuration parameters
        navigationController.isNavigationBarHidden = true
        window.rootViewController = navigationController
        window.makeKeyAndVisible()
        
        // Route straight to login for demonstration setup. In production, this checks KeyChain secure tokens.
        showLoginGateway()
    }
    
    /// Instantiates and routes the user into the programmatic UIKit login screen flow.
    private func showLoginGateway() {
        // Resolve our core abstraction contract requirements safely via our DI service locator container
        let client = dependencyContainer.resolve(HTTPClient.self)
        
        let loginViewModel = LoginViewModel(httpClient: client)
        let loginVC = LoginViewController(viewModel: loginViewModel) { [weak self] in
            // Execute a root routing transition path upon verified account validation
            self?.showClaimsDashboard()
        }
        
        // Clear previous navigation memory frames to avoid multi-retained view pointer memory leaks
        navigationController.setViewControllers([loginVC], animated: true)
    }
    
    /// Wraps and instantiates the modern SwiftUI claims view dashboard seamlessly inside the root window wrapper.
    private func showClaimsDashboard() {
        let client = dependencyContainer.resolve(HTTPClient.self)
        let storage = dependencyContainer.resolve(ClaimsLocalStorage.self)
        
        let dashboardViewModel = ClaimsListViewModel(httpClient: client, localStorage: storage)
        
        // Host our declarative SwiftUI layout natively inside a UIKit UIHostingController container shell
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
                let storage = self?.dependencyContainer.resolve(ClaimsLocalStorage.self)
                
                // Clear local hardware runtime databases to preserve off-grid device privacy metrics
                try? await storage?.clearLocalCache()
                
                // Swap the root view tree instantly back to the gateway login interface frame
                self?.showLoginGateway()
            }
        })
        
        navigationController.present(alert, animated: true, completion: nil)
    }
}
