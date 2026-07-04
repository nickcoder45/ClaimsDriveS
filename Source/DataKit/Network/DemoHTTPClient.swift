import Foundation
import CoreKit

/// A local demo HTTP client that simulates authentication and claims sync without a live backend.
/// Used for simulator development until production API endpoints are available.
public final class DemoHTTPClient: HTTPClient, @unchecked Sendable {
    
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    
    public init() {
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }
    
    public func execute<T: Decodable>(request: URLRequest) async throws -> T {
        try await Task.sleep(nanoseconds: 400_000_000)
        
        let payload: any Encodable
        
        switch request.httpMethod?.uppercased() {
        case "POST":
            payload = UserDTO(
                id: "demo-user-001",
                email: "demo@claimsdrive.com",
                fullName: "Demo Policyholder",
                accessToken: "demo-access-token"
            )
        case "GET":
            payload = Self.sampleClaims
        default:
            throw NetworkError.invalidURL
        }
        
        let data = try encoder.encode(payload)
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingError(error.localizedDescription)
        }
    }
    
    private static let sampleClaims: [ClaimDTO] = [
        ClaimDTO(
            claimId: "CLM-2026-001",
            policyNumber: "POL-458921",
            type: "Auto Collision",
            status: "In Review",
            incidentDate: "2026-05-12",
            adjustorName: "Sarah Mitchell",
            adjustorEmail: "s.mitchell@claimsdrive.com",
            estimatedPayout: 4250.00,
            description: "Rear-end collision at intersection. Vehicle damage to bumper and trunk."
        ),
        ClaimDTO(
            claimId: "CLM-2026-002",
            policyNumber: "POL-458921",
            type: "Property Water Damage",
            status: "Approved",
            incidentDate: "2026-04-03",
            adjustorName: "James Porter",
            adjustorEmail: "j.porter@claimsdrive.com",
            estimatedPayout: 12800.00,
            description: "Basement flooding from burst pipe. Flooring and drywall replacement required."
        ),
        ClaimDTO(
            claimId: "CLM-2025-014",
            policyNumber: "POL-458921",
            type: "Windshield Replacement",
            status: "Closed",
            incidentDate: "2025-11-18",
            adjustorName: "Elena Ruiz",
            adjustorEmail: "e.ruiz@claimsdrive.com",
            estimatedPayout: 680.00,
            description: "Highway debris impact. OEM windshield installed and claim resolved."
        )
    ]
}
