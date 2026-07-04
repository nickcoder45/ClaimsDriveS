import UIKit
import CoreKit
import DataKit

/// The definitive main entry point for the ClaimsDrive application binary execution lifecycle.
@main
public final class AppDelegate: UIResponder, UIApplicationDelegate {
    
    public var window: UIWindow?
    private var appCoordinator: AppCoordinator?
    
    public func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        Task { @MainActor in
            let container = DependencyContainer.shared
            
            await container.register(HTTPClient.self) {
                DemoHTTPClient()
            }
            
            await container.register(ClaimsLocalStorage.self) {
                CoreDataClaimsStorage()
            }
            
            let window = UIWindow(frame: UIScreen.main.bounds)
            self.window = window
            
            let coordinator = AppCoordinator(window: window)
            self.appCoordinator = coordinator
            coordinator.start()
        }
        
        return true
    }
}
