
import SwiftUI

struct ContentView: View {
    @ObservedObject var loginVM: LoginViewModel
    let api: APIClient
    
    init(auth: AuthManager, api: APIClient) {
        self.loginVM = LoginViewModel(auth: auth)
        self.api = api
    }
    
    var body: some View {
        Group {
            if loginVM.isLoggedIn {
                ItemsListView(api: api, onLogout: {
                    loginVM.logout()
                })
            } else {
                NavigationStack {
                    LoginView(vm: loginVM)
                        .navigationTitle("Bug Haven")
                }
            }
        }
    }
}
