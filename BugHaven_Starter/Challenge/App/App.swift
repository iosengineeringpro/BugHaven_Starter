
import SwiftUI

@main
struct SpeechifySampleApp: App {
    private let auth = AuthManager()
    private let api: APIClient = RealAPIClient()
    
    var body: some Scene {
        WindowGroup {
            ContentView(auth: auth, api: api)
        }
    }
}
