
import Foundation

// NOTE: Not marked @MainActor on purpose; observe threading issues when updating UI-facing properties.
final class LoginViewModel: ObservableObject {
    @Published var username: String = ""
    @Published var password: String = ""
    @Published var isLoggingIn: Bool = false
    @Published var errorMessage: String? = nil
    @Published var isLoggedIn: Bool = false
    
    private let auth: AuthManager
    
    init(auth: AuthManager) {
        self.auth = auth
    }
    
    func login() {
        errorMessage = nil
        isLoggingIn = true
        
        auth.login(username: username, password: password) { [weak self] result in
            guard let self else { return }
            switch result {
            case .success:
                self.isLoggedIn = true // BUG: Not necessarily on main
            case .failure(let err):
                self.errorMessage = String(describing: err)
            }
            self.isLoggingIn = false // BUG: Timing vs double-taps may leave spinner wrong
        }
    }
    
    func logout() {
        auth.logout()
        isLoggedIn = false
    }
}
