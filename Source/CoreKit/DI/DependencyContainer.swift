import Foundation

/// A thread-safe, actor-isolated Dependency Injection Container designed for modular Swift Concurrency.
/// This fulfills the enterprise requirement for robust Dependency Injection and modern Swift 6 fundamentals.
public actor DependencyContainer {
    
    /// Shared singleton instance for application-wide scoped dependencies.
    public static let shared = DependencyContainer()
    
    // Private initializer to enforce singleton usage across modules.
    private init() {}
    
    // Type-safe storage mapping a structural string key to a dependency factory closure.
    private var factories: [String: @Sendable () -> Any] = [:]
    
    // Type-safe storage caching instantiated singleton instances.
    private var cache: [String: Any] = [:]
    
    /// Registers a dependency factory for a given protocol type.
    /// - Parameters:
    ///   - type: The protocol or type interface to register.
    ///   - factory: The closure executing initialization when requested.
    public func register<T>(_ type: T.Type, factory: @escaping @Sendable () -> T) {
        let key = String(reflecting: type)
        factories[key] = { factory() }
    }
    
    /// Resolves and returns a registered dependency.
    /// - Parameter type: The protocol or type interface to resolve.
    /// - Returns: The concrete object matching the registered protocol type.
    public func resolve<T>(_ type: T.Type) -> T {
        let key = String(reflecting: type)
        
        // Return from cache if it's already instantiated
        if let cachedService = cache[key] as? T {
            return cachedService
        }
        
        // Invoke the factory closure to create the instance
        guard let factory = factories[key], let service = factory() as? T else {
            fatalError("⚠️ CoreKit.DependencyContainer: Dev Error - '\(key)' requested before registration.")
        }
        
        // Cache the service instance for subsequent lifecycle calls
        cache[key] = service
        return service
    }
    
    /// Clears the internal cache and factories. Used strictly during unit testing isolation.
    internal func resetForTesting() {
        factories.removeAll()
        cache.removeAll()
    }
}
