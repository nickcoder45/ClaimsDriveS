import UIKit

/// A protocol-oriented contract defining navigation routing logic.
/// Removes presentation responsibilities from ViewControllers to prevent tight coupling.
@MainActor
public protocol Coordinator: AnyObject {
    
    /// The reference array maintaining retain cycles of nested feature sub-coordinators.
    var childCoordinators: [Coordinator] { get set }
    
    /// The underlying native navigation stack injection handle.
    var navigationController: UINavigationController { get set }
    
    /// Initiates the coordinator flow lifecycle.
    func start()
}
