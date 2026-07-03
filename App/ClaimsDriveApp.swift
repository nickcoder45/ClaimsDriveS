import SwiftUI
import UIKit
import CoreKit
import DataKit

/// The definitive main entry point for the ClaimsDrive application binary execution lifecycle.
@main
struct ClaimsDriveApp: App {
    
    // Inject the native UIKit application delegate lifecycle pipeline layer
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        WindowGroup {
            // This is a programmatic UIKit window shell layout.
            // Content presentation is completely handled by the root AppCoordinator.
            EmptyView()
        }
    }
}

/// A custom UIApplicationDelegate handling launch bootstrap procedures and DI registry mapping.
public final class AppDelegate: NSObject, UIApplicationDelegate, @unchecked Sendable {
    
    private var appCoordinator: AppCoordinator?
    
    public func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        
        // 1. Initialize the global thread-safe dependency locator targets
        Task {
            let container = DependencyContainer.shared
            
            // Map the concrete live implementations to our core interface protocol contracts
            await container.register(HTTPClient.self) {
                URLSessionHTTPClient()
            }
            
            await container.register(ClaimsLocalStorage.self) {
                CoreDataClaimsStorage()
            }
            
            // 2. Build the main UIWindow viewport frame
            await MainActor.run {
                guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene else { return }
                
                let window = UIWindow(windowScene: windowScene)
                let coordinator = AppCoordinator(window: window)
                
                self.appCoordinator = coordinator
                
                // Boot the master coordinator lifecycle flow routing track
                coordinator.start()
            }
        }
        
        return true
    }
}
