import SwiftUI

struct RootView: View {
    @Environment(AuthStore.self) private var auth

    var body: some View {
        Group {
            if auth.isSignedIn {
                WalletHomeView()
            } else {
                SignInView()
            }
        }
        .task {
            await auth.restoreSession()
        }
    }
}
