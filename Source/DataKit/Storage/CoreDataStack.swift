import Foundation
import CoreData

/// An enterprise-grade, performance-optimized Core Data stack wrapper.
/// Utilizes background contexts to prevent UI glitches during high-volume data saving.
public final class CoreDataStack: @unchecked Sendable {
    
    /// Shared instance for global application-wide data access.
    public static let shared = CoreDataStack()
    
    private let containerName = "ClaimsDrive"
    
    /// The master persistent container engine.
    public let persistentContainer: NSPersistentContainer
    
    /// The primary view context bound strictly to the Main Thread for UI rendering.
    @MainActor
    public var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }
    
    private init() {
        // Look for the compiled data model inside our local package bundle framework
        guard let modelURL = Bundle.module.url(forResource: containerName, withExtension: "momd"),
              let managedObjectModel = NSManagedObjectModel(contentsOf: modelURL) else {
            fatalError("⚠️ DataKit.CoreDataStack: Failed to locate or load model file '\(containerName).xcdatamodeld'.")
        }
        
        self.persistentContainer = NSPersistentContainer(name: containerName, managedObjectModel: managedObjectModel)
        
        // Apply performance rules before loading files onto disk
        if let description = persistentContainer.persistentStoreDescriptions.first {
            description.setOption(true as NSNumber, forKey: NSMigratePersistentStoresAutomaticallyOption)
            description.setOption(true as NSNumber, forKey: NSInferMappingModelAutomaticallyOption)
        }
        
        persistentContainer.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("⚠️ DataKit.CoreDataStack: Critical failure loading persistent stores: \(error), \(error.userInfo)")
            }
        }
        
        // FIX: Instantiate a localized policy type to completely satisfy strict Swift 6 Concurrency isolation bounds
        let safeMergePolicy = NSMergePolicy(mergeType: .mergeByPropertyObjectTrumpMergeType)
        persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
        persistentContainer.viewContext.mergePolicy = safeMergePolicy
    }
    
    /// Generates a temporary background execution context for intensive decoding or background parsing.
    /// Runs completely independent of the Main Thread to guarantee zero UI layout lag.
    public func newBackgroundContext() -> NSManagedObjectContext {
        let context = persistentContainer.newBackgroundContext()
        context.automaticallyMergesChangesFromParent = true
        
        // FIX: Supply the isolated local policy setup to background workers safely
        let backgroundSafeMergePolicy = NSMergePolicy(mergeType: .mergeByPropertyObjectTrumpMergeType)
        context.mergePolicy = backgroundSafeMergePolicy
        
        return context
    }
    
    /// Standard utility to save a context changes back into the disk hardware safely.
    /// - Parameter context: The specific context targeting disk verification operations.
    public func saveContext(_ context: NSManagedObjectContext) throws {
        if context.hasChanges {
            try context.save()
        }
    }
}
