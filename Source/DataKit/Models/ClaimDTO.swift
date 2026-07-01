import Foundation

/// The server-side Data Transfer Object representing an individual insurance claim.
/// Fully handles server fields and maps cleanly into local presentation states.
public struct ClaimDTO: Codable, Sendable, Equatable {
    public let claimId: String
    public let policyNumber: String
    public let type: String
    public let status: String
    public let incidentDate: String
    public let adjustorName: String
    public let adjustorEmail: String
    public let estimatedPayout: Double
    public let description: String
    
    public init(
        claimId: String,
        policyNumber: String,
        type: String,
        status: String,
        incidentDate: String,
        adjustorName: String,
        adjustorEmail: String,
        estimatedPayout: Double,
        description: String
    ) {
        self.claimId = claimId
        self.policyNumber = policyNumber
        self.type = type
        self.status = status
        self.incidentDate = incidentDate
        self.adjustorName = adjustorName
        self.adjustorEmail = adjustorEmail
        self.estimatedPayout = estimatedPayout
        self.description = description
    }
}
