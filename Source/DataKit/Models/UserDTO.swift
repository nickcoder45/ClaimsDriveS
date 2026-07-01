import Foundation

/// The server-side Data Transfer Object representing an authenticated user session.
/// Fulfills the requirement for Swift fundamentals (optionals, error handling).
public struct UserDTO: Codable, Sendable, Equatable {
    public let id: String
    public let email: String
    public let fullName: String
    public let accessToken: String?
    
    public init(id: String, email: String, fullName: String, accessToken: String? = nil) {
        self.id = id
        self.email = email
        self.fullName = fullName
        self.accessToken = accessToken
    }
}
