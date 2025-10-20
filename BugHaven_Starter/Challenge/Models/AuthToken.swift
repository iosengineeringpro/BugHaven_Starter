
import Foundation

struct AuthToken: Codable, Equatable {
    let value: String
    let issuedAt: Date
}
