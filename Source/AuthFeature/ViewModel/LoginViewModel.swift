import Foundation
import CoreKit

/// A modern, MainActor-isolated presentation state machine managing authentication logic.
/// Fully separates business rules and asynchronous server verification tasks from UIKit views.
@MainActor
public final class LoginViewModel {
    
    // Dependencies injected via protocol contracts
    private let validationEngine: LoginValidation
    private let httpClient: HTTPClient
    
    // UI State Properties (Observed by the view layer)
    public var emailInput: String = ""
    public var passwordInput: String = ""
    public private(set) var isLoading: Bool = false
    public private(set) var errorMessage: String? = nil
    public private(set) var isAuthenticated: Bool = false
    
    /// Initializes the Login View Model with core dependency contracts.
    public init(validationEngine: LoginValidation = LoginValidation(), httpClient: HTTPClient) {
        self.validationEngine = validationEngine
        self.httpClient = httpClient
    }
    
    /// Executes the primary user login task asynchronously.
    public func performLogin() async {
        // Clear previous state warnings
        errorMessage = nil
        
        // 1. Execute local field boundary validation checks
        guard validationEngine.isValidEmail(emailInput) else {
            errorMessage = "Please enter a structurally valid email address."
            return
        }
        
        guard validationEngine.isValidPassword(passwordInput) else {
            errorMessage = "Password must meet the strict 8-character enterprise threshold."
            return
        }
        
        // 2. Transition state machine to running status indicator
        isLoading = true
        
        // 3. Assemble the production-grade network URL request
        guard let url = URL(string: "https://claimsdrive-insurance.com") else {
            isLoading = false
            errorMessage = "Internal system configuration routing error."
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Encode login parameters into a secure data payload dictionary
        let body: [String: String] = ["email": emailInput, "password": passwordInput]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        // 4. Dispatch the async request over our isolated network layer
        do {
            let _: LoginResponse = try await httpClient.execute(request: request)
            
            // Success transition path
            isAuthenticated = true
            errorMessage = nil
        } catch {
            // Unpack our typed NetworkError exceptions safely without generic fallback bugs
            if let networkError = error as? NetworkError {
                errorMessage = networkError.localizedDescription
            } else {
                errorMessage = error.localizedDescription
            }
            isAuthenticated = false
        }
        
        // 5. Tear down background indicator states smoothly on completion
        isLoading = false
    }
}

/// Decodes the authentication payload returned by the network layer.
private struct LoginResponse: Decodable, Sendable {
    let id: String
    let email: String
    let fullName: String
    let accessToken: String?
}
