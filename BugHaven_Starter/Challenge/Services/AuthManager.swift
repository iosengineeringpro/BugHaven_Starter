
import Foundation

// Intentionally buggy auth manager with race conditions.
final class AuthManager {
    private(set) var token: AuthToken? = nil
    private(set) var isAuthenticated: Bool = false
    
    // Simulate async login that sometimes races with itself
    func login(username: String, password: String, completion: @escaping (Result<AuthToken, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + .milliseconds(Int.random(in: 100...400))) {
            if username.isEmpty || password.isEmpty || Bool.random() {
                completion(.failure(APIError.unauthorized))
                return
            }
            let new = AuthToken(value: UUID().uuidString, issuedAt: Date())
            self.token = new
            self.isAuthenticated = true
            completion(.success(new))
        }
    }
    
    func logout() {
        token = nil
        isAuthenticated = false
    }
}
