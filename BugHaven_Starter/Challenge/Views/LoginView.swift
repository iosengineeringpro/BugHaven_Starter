
import SwiftUI

struct LoginView: View {
    @ObservedObject var vm: LoginViewModel
    
    var body: some View {
        VStack(spacing: 12) {
            Text("Login").font(.largeTitle).padding(.top, 20)
            TextField("Username", text: $vm.username)
                .textFieldStyle(.roundedBorder)
            SecureField("Password", text: $vm.password)
                .textFieldStyle(.roundedBorder)
            
            if let err = vm.errorMessage {
                Text(err).foregroundColor(.red)
            }
            
            Button {
                vm.login()
            } label: {
                if vm.isLoggingIn {
                    ProgressView()
                } else {
                    Text("Log In")
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(vm.isLoggingIn)
            
            Spacer()
        }
        .padding()
    }
}
