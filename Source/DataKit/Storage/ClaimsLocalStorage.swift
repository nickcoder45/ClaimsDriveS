import Foundation
import CoreData

/// A protocol-oriented contract defining local database interactions for insurance claims.
/// Allows seamless injection of mock databases during business logic validation.
public protocol ClaimsLocalStorage: Sendable {
    
    /// Fetches all cached insurance claims stored on the physical device disk.
    func fetchLocalClaims() async throws -> [ClaimDTO]
    
    /// Persists an array of server-side data transfer objects directly into Core Data.
    func saveRemoteClaims(_ claims: [ClaimDTO]) async throws
    
    /// Inserts a single user-created claim into the local Core Data cache.
    func addClaim(_ claim: ClaimDTO) async throws
    
    /// Removes a claim from the local Core Data cache by its unique identifier.
    func deleteClaim(claimId: String) async throws
    
    /// Wipes the local database cache entirely during a secure logout sequence.
    func clearLocalCache() async throws
}

/// A concrete execution layer managing insurance claim database read/write actions.
public final class CoreDataClaimsStorage: ClaimsLocalStorage, @unchecked Sendable {
    
    private let coreDataStack: CoreDataStack
    
    /// Initializes the storage layer with a target persistent stack wrapper.
    public init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
    }
    
    public func fetchLocalClaims() async throws -> [ClaimDTO] {
        let context = coreDataStack.persistentContainer.viewContext
        
        return try await context.perform {
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CDClaim")
            let managedObjects = try context.fetch(fetchRequest)
            
            return managedObjects.map { obj in
                ClaimDTO(
                    claimId: obj.value(forKey: "claimId") as? String ?? "",
                    policyNumber: obj.value(forKey: "policyNumber") as? String ?? "",
                    type: obj.value(forKey: "type") as? String ?? "",
                    status: obj.value(forKey: "status") as? String ?? "",
                    incidentDate: obj.value(forKey: "incidentDate") as? String ?? "",
                    adjustorName: obj.value(forKey: "adjustorName") as? String ?? "",
                    adjustorEmail: obj.value(forKey: "adjustorEmail") as? String ?? "",
                    estimatedPayout: obj.value(forKey: "estimatedPayout") as? Double ?? 0.0,
                    description: obj.value(forKey: "claimDescription") as? String ?? ""
                )
            }
        }
    }
    
    public func saveRemoteClaims(_ claims: [ClaimDTO]) async throws {
        let backgroundContext = coreDataStack.newBackgroundContext()
        
        try await backgroundContext.perform {
            for claim in claims {
                let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CDClaim")
                fetchRequest.predicate = NSPredicate(format: "claimId == %@", claim.claimId)
                
                let existingObjects = try backgroundContext.fetch(fetchRequest)
                let claimObject: NSManagedObject
                
                if let existing = existingObjects.first {
                    claimObject = existing
                } else {
                    guard let entity = NSEntityDescription.entity(forEntityName: "CDClaim", in: backgroundContext) else {
                        throw NSError(domain: "DataKit.Storage", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to locate entity entry definition."])
                    }
                    claimObject = NSManagedObject(entity: entity, insertInto: backgroundContext)
                }
                
                claimObject.setValue(claim.claimId, forKey: "claimId")
                claimObject.setValue(claim.policyNumber, forKey: "policyNumber")
                claimObject.setValue(claim.type, forKey: "type")
                claimObject.setValue(claim.status, forKey: "status")
                claimObject.setValue(claim.incidentDate, forKey: "incidentDate")
                claimObject.setValue(claim.adjustorName, forKey: "adjustorName")
                claimObject.setValue(claim.adjustorEmail, forKey: "adjustorEmail")
                claimObject.setValue(claim.estimatedPayout, forKey: "estimatedPayout")
                claimObject.setValue(claim.description, forKey: "claimDescription")
            }
            
            try self.coreDataStack.saveContext(backgroundContext)
        }
    }
    
    public func addClaim(_ claim: ClaimDTO) async throws {
        let backgroundContext = coreDataStack.newBackgroundContext()
        
        try await backgroundContext.perform {
            guard let entity = NSEntityDescription.entity(forEntityName: "CDClaim", in: backgroundContext) else {
                throw NSError(domain: "DataKit.Storage", code: 500, userInfo: [NSLocalizedDescriptionKey: "Failed to locate entity entry definition."])
            }
            
            let claimObject = NSManagedObject(entity: entity, insertInto: backgroundContext)
            claimObject.setValue(claim.claimId, forKey: "claimId")
            claimObject.setValue(claim.policyNumber, forKey: "policyNumber")
            claimObject.setValue(claim.type, forKey: "type")
            claimObject.setValue(claim.status, forKey: "status")
            claimObject.setValue(claim.incidentDate, forKey: "incidentDate")
            claimObject.setValue(claim.adjustorName, forKey: "adjustorName")
            claimObject.setValue(claim.adjustorEmail, forKey: "adjustorEmail")
            claimObject.setValue(claim.estimatedPayout, forKey: "estimatedPayout")
            claimObject.setValue(claim.description, forKey: "claimDescription")
            
            try self.coreDataStack.saveContext(backgroundContext)
        }
    }
    
    public func deleteClaim(claimId: String) async throws {
        let backgroundContext = coreDataStack.newBackgroundContext()
        
        try await backgroundContext.perform {
            let fetchRequest = NSFetchRequest<NSManagedObject>(entityName: "CDClaim")
            fetchRequest.predicate = NSPredicate(format: "claimId == %@", claimId)
            
            let matchingObjects = try backgroundContext.fetch(fetchRequest)
            for object in matchingObjects {
                backgroundContext.delete(object)
            }
            
            try self.coreDataStack.saveContext(backgroundContext)
        }
    }
    
    public func clearLocalCache() async throws {
        let backgroundContext = coreDataStack.newBackgroundContext()
        
        try await backgroundContext.perform {
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "CDClaim")
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            
            try backgroundContext.execute(deleteRequest)
            try self.coreDataStack.saveContext(backgroundContext)
        }
    }
}
