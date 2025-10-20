import XCTest
import Combine
@testable import BugHaven_Starter

final class BugHaven_StarterTests: XCTestCase {
    var api: RealAPIClient!
    
    override func setUp() {
        super.setUp()
        api = RealAPIClient()
    }
    
    func test_async_fetch_returns_items() async throws {
        do {
            let items = try await api.fetchItemsAsync()
            XCTAssertFalse(items.isEmpty)
        } catch {
            // NOTE: Flaky by design initially; stabilize your API layer to reduce flakiness.
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func test_combine_fetch_returns_items() {
        let exp = expectation(description: "combine")
        var bag = Set<AnyCancellable>()
        
        api.fetchItemsPublisher()
            .sink(receiveCompletion: { completion in
                if case .failure(let err) = completion {
                    XCTFail("Unexpected error: \(err)")
                }
                exp.fulfill()
            }, receiveValue: { items in
                XCTAssertFalse(items.isEmpty)
            })
            .store(in: &bag)
        
        wait(for: [exp], timeout: 2.0)
    }

}
