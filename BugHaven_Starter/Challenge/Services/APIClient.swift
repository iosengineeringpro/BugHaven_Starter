
import Foundation
import Combine

protocol APIClient {
    // Callback/GCD
    func fetchItemsCallback(completion: @escaping (Result<[Item], Error>) -> Void)
    
    // Combine
    func fetchItemsPublisher() -> AnyPublisher<[Item], Error>
    
    // Swift Concurrency
    func fetchItemsAsync() async throws -> [Item]
}

enum APIError: Error {
    case unauthorized
    case network
    case decoding
    case unknown
}
