
import Foundation
import Combine

// Intentionally buggy reference implementation.
// You will fix thread handling, cancellation, and error mapping.
final class RealAPIClient: APIClient {
    private let queue = DispatchQueue(label: "api", qos: .userInitiated)
    
    // Simulated backend
    private func simulateNetwork() -> [Item] {
        // Occasionally return duplicates to test UI robustness
        var items = Item.mock(count: 8)
        if Bool.random() {
            items.append(items.first!)
        }
        return items
    }
    
    // MARK: - Callbacks
    func fetchItemsCallback(completion: @escaping (Result<[Item], Error>) -> Void) {
        // BUG: Using global queue without control; sometimes calls back on a background thread.
        queue.asyncAfter(deadline: .now() + .milliseconds(Int.random(in: 100...600))) {
            if Bool.random() { // flaky error
                completion(.failure(APIError.network))
                return
            }
            let items = self.simulateNetwork()
            completion(.success(items))
        }
    }
    
    // MARK: - Combine
    func fetchItemsPublisher() -> AnyPublisher<[Item], Error> {
        Just(simulateNetwork())
            .tryMap { $0 }
            .delay(for: .milliseconds(Int.random(in: 150...500)), scheduler: queue)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Swift Concurrency
    func fetchItemsAsync() async throws -> [Item] {
        try? await Task.sleep(nanoseconds: UInt64(Int.random(in: 150_000_000...500_000_000)))
        if Bool.random() { throw APIError.unknown } // flaky error
        return simulateNetwork()
    }
}
