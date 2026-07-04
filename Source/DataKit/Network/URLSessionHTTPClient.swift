import Foundation
import CoreKit

/// A concrete implementation of the HTTPClient protocol utilizing native URLSession.
/// Implements strict Swift 6 Concurrency and maps network events to clean typed exceptions.
public final class URLSessionHTTPClient: HTTPClient, @unchecked Sendable {
    
    private let session: URLSession
    private let decoder: JSONDecoder
    
    /// Initializes the HTTP client with an optional custom URLSession configuration.
    /// - Parameter session: The session architecture layer to execute tasks over.
    public init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        // Enforce standard enterprise snake_case decoding rules for dates if applicable
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }
    
    public func execute<T: Decodable>(request: URLRequest) async throws -> T {
        let data: Data
        let response: URLResponse
        
        // Execute the asynchronous request over the network layer
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            let nsError = error as NSError
            if nsError.domain == NSURLErrorDomain {
                switch nsError.code {
                case NSURLErrorNotConnectedToInternet:
                    throw NetworkError.noInternet
                case NSURLErrorCannotFindHost, NSURLErrorCannotConnectToHost, NSURLErrorDNSLookupFailed:
                    throw NetworkError.connectionFailed(error.localizedDescription)
                default:
                    throw NetworkError.connectionFailed(error.localizedDescription)
                }
            }
            throw NetworkError.connectionFailed(error.localizedDescription)
        }
        
        // Validate the HTTP response header code
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            // Attempt to parse the valid payload into the generic Decodable structural type
            do {
                return try decoder.decode(T.self, from: data)
            } catch {
                throw NetworkError.decodingError(error.localizedDescription)
            }
        case 401:
            throw NetworkError.unauthorized
        default:
            throw NetworkError.apiError(statusCode: httpResponse.statusCode)
        }
    }
}
