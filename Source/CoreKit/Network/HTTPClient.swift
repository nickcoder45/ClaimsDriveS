import Foundation

/// A protocol-oriented contract defining asynchronous data task execution.
/// Allows seamless injection of mock network layers during isolated logic unit testing.
public protocol HTTPClient: Sendable {
    
    /// Executes a network request using modern Swift Concurrency.
    /// - Parameter request: The configured URLRequest target.
    /// - Returns: A decoded Decodable instance matching the expected response object.
    /// - Throws: A typed NetworkError exception upon structural failure.
    func execute<T: Decodable>(request: URLRequest) async throws -> T
}
