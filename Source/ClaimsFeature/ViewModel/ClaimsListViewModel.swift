import Foundation
import CoreKit
import DataKit

/// A modern, state-driven Presentation ViewModel governing the claims dashboard.
/// Leverages modern Swift Concurrency and acts as the data source for our SwiftUI list layer.
@MainActor
public final class ClaimsListViewModel {
    
    // Dependencies injected via abstract structural contracts
    private let httpClient: HTTPClient
    private let localStorage: ClaimsLocalStorage
    
    // Observed UI States
    public private(set) var claims: [ClaimDTO] = []
    public private(set) var isLoading: Bool = false
    public private(set) var errorMessage: String? = nil
    
    /// Initializes the Claims List View Model with required repository contracts.
    public init(httpClient: HTTPClient, localStorage: ClaimsLocalStorage) {
        self.httpClient = httpClient
        self.localStorage = localStorage
    }
    
    /// Coordinates loading operations by prioritizing local cached data before executing live API refreshes.
    public func loadClaims() async {
        errorMessage = nil
        
        // 1. Instantly pull items from our local Core Data disk database to keep the UI immediate
        do {
            self.claims = try await localStorage.fetchLocalClaims()
        } catch {
            self.errorMessage = "Failed to load cached insurance file history."
        }
        
        // 2. Automatically dispatch a background refresh network data sync pass
        await refreshClaimsFromServer()
    }
    
    /// Forces a clean synchronization loop pulling fresh data targets from the remote cloud network.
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
            // Fetch raw decoded array records via our abstract network target client
            let remoteClaims: [ClaimDTO] = try await httpClient.execute(request: request)
            
            // Persist the clean network state directly down into our Core Data storage disk cache
            try await localStorage.saveRemoteClaims(remoteClaims)
            
            // Read fresh unified state assets back into memory to redraw our views smoothly
            self.claims = try await localStorage.fetchLocalClaims()
        } catch {
            // Intercept errors safely without crashing the main application thread execution tree
            if let networkError = error as? NetworkError {
                self.errorMessage = networkError.localizedDescription
            } else {
                self.errorMessage = error.localizedDescription
            }
            
            // Fall back gracefully: if network fails, we retain our previously loaded offline items!
            if self.claims.isEmpty {
                self.errorMessage = "Offline mode active. No cached claim information discovered on device."
            }
        }
        
        isLoading = false
    }
}
