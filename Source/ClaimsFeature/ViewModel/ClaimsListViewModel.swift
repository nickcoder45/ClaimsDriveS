import Foundation
import Combine
import CoreKit
import DataKit

/// A modern, state-driven Presentation ViewModel governing the claims dashboard.
/// Leverages modern Swift Concurrency and acts as the data source for our SwiftUI list layer.
@MainActor
public final class ClaimsListViewModel: ObservableObject {
    
    private let httpClient: HTTPClient
    private let localStorage: ClaimsLocalStorage
    
    @Published public private(set) var claims: [ClaimDTO] = []
    @Published public private(set) var isLoading: Bool = false
    @Published public private(set) var errorMessage: String? = nil
    
    public init(httpClient: HTTPClient, localStorage: ClaimsLocalStorage) {
        self.httpClient = httpClient
        self.localStorage = localStorage
    }
    
    public func loadClaims() async {
        errorMessage = nil
        
        do {
            self.claims = try await localStorage.fetchLocalClaims()
        } catch {
            self.errorMessage = "Failed to load cached insurance file history."
        }
        
        await refreshClaimsFromServer()
    }
    
    public func refreshClaimsFromServer() async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        guard let url = URL(string: "https://claimsdrive-insurance.com") else {
            isLoading = false
            errorMessage = "Internal connection endpoint error."
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        do {
            let remoteClaims: [ClaimDTO] = try await httpClient.execute(request: request)
            try await localStorage.saveRemoteClaims(remoteClaims)
            self.claims = try await localStorage.fetchLocalClaims()
        } catch {
            if let networkError = error as? NetworkError {
                self.errorMessage = networkError.localizedDescription
            } else {
                self.errorMessage = error.localizedDescription
            }
            
            if self.claims.isEmpty {
                self.errorMessage = "Offline mode active. No cached claim information discovered on device."
            }
        }
        
        isLoading = false
    }
    
    public func addClaim(
        type: String,
        policyNumber: String,
        status: String,
        incidentDate: String,
        adjustorName: String,
        adjustorEmail: String,
        estimatedPayout: Double,
        description: String
    ) async -> Bool {
        let trimmedType = type.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPolicy = policyNumber.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedType.isEmpty else {
            errorMessage = "Claim type is required."
            return false
        }
        
        guard !trimmedPolicy.isEmpty else {
            errorMessage = "Policy number is required."
            return false
        }
        
        let claim = ClaimDTO(
            claimId: "CLM-\(UUID().uuidString.prefix(8).uppercased())",
            policyNumber: trimmedPolicy,
            type: trimmedType,
            status: status,
            incidentDate: incidentDate,
            adjustorName: adjustorName.trimmingCharacters(in: .whitespacesAndNewlines),
            adjustorEmail: adjustorEmail.trimmingCharacters(in: .whitespacesAndNewlines),
            estimatedPayout: estimatedPayout,
            description: description.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        
        do {
            try await localStorage.addClaim(claim)
            self.claims = try await localStorage.fetchLocalClaims()
            errorMessage = nil
            return true
        } catch {
            errorMessage = "Failed to save the new claim."
            return false
        }
    }
    
    public func deleteClaims(at offsets: IndexSet) async {
        let claimsToDelete = offsets.map { claims[$0] }
        
        do {
            for claim in claimsToDelete {
                try await localStorage.deleteClaim(claimId: claim.claimId)
            }
            self.claims = try await localStorage.fetchLocalClaims()
            errorMessage = nil
        } catch {
            errorMessage = "Failed to delete the selected claim."
        }
    }
}
