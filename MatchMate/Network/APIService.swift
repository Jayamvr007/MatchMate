import Foundation
import Combine

// MARK: - API Endpoints

enum APIEndpoint {
    static let randomUsers = "https://randomuser.me/api/?results=10"
}

// MARK: - Network Errors

enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case decodingFailed(Error)
    case requestFailed(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:            return "Invalid API endpoint URL."
        case .noData:                return "No data received from server."
        case .decodingFailed(let e): return "Failed to parse response: \(e.localizedDescription)"
        case .requestFailed(let e):  return "Request failed: \(e.localizedDescription)"
        }
    }
}

// MARK: - API Service

final class APIService {

    static let shared = APIService()
    private init() {}

    /// Fetches 10 user profiles from randomuser.me
    /// Returns a Combine publisher — callers handle threading via .receive(on:)
    func fetchUsers() -> AnyPublisher<[UserProfile], NetworkError> {
        guard let url = URL(string: APIEndpoint.randomUsers) else {
            return Fail(error: NetworkError.invalidURL).eraseToAnyPublisher()
        }

        var request = URLRequest(url: url, timeoutInterval: 15)
        request.httpMethod = "GET"

        return URLSession.shared
            .dataTaskPublisher(for: request)
            .mapError { NetworkError.requestFailed($0) }
            .map(\.data)
            .decode(type: RandomUserResponse.self, decoder: JSONDecoder())
            .mapError { error -> NetworkError in
                if let decodingError = error as? DecodingError {
                    return .decodingFailed(decodingError)
                }
                return .requestFailed(error)
            }
            .map(\.results)
            .eraseToAnyPublisher()
    }
}
