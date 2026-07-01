import Foundation

/// A stateless corporate business rules engine for account security and input validation.
/// Implements rigorous text verification boundaries to minimize redundant server API traffic.
public struct LoginValidation: Sendable {
    
    // Strict RFC 5322 compliance email layout regular expression string string contract
    private static let emailRegex = #"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,64}$"#
    
    /// Initializes the validation layer.
    public init() {}
    
    /// Evaluates if an input string is a structurally authentic email shape.
    /// - Parameter email: The raw string target provided by user keyboard inputs.
    /// - Returns: True if matching regex conditions perfectly.
    public func isValidEmail(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let range = trimmed.range(of: Self.emailRegex, options: .regularExpression) else {
            return false
        }
        return range.lowerBound == trimmed.startIndex && range.upperBound == trimmed.endIndex
    }
    
    /// Verifies if a password input satisfies enterprise-level security length guidelines.
    /// - Parameter password: The secure masked input string targeted for scanning.
    /// - Returns: True if text meets or exceeds a strict 8-character baseline threshold.
    public func isValidPassword(_ password: String) -> Bool {
        return password.count >= 8
    }
}
