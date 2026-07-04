import Foundation

/// Defines explicit network failure scenarios to prevent silent app crashes.
/// Fulfills the State Farm requirement for robust error handling and Swift fundamentals.
public enum NetworkError: Error, LocalizedError, Equatable {
    case invalidURL
    case invalidResponse
    case decodingError(String)
    case apiError(statusCode: Int)
    case unauthorized
    case noInternet
    case connectionFailed(String)
    
    public var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "The endpoint URL is invalid."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .decodingError(let message):
            return "Failed to parse data payload: \(message)"
        case .apiError(let statusCode):
            return "Server responded with status code: \(statusCode)"
        case .unauthorized:
            return "Session expired or unauthorized credentials."
        case .noInternet:
            return "No active internet connection discovered."
        case .connectionFailed(let message):
            return "Unable to reach server: \(message)"
        }
    }
}
