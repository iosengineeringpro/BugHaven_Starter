
import Foundation

struct Item: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var detail: String
    
    static func mock(count: Int = 10) -> [Item] {
        (0..<count).map { i in
            Item(id: UUID(), title: "Item #\(i)", detail: "Detail for item #\(i)")
        }
    }
}
