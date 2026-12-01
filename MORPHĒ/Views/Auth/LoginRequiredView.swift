import SwiftUI

// Shown on tabs that need an account (Saved, Collections, Profile)
struct LoginRequiredView: View {
    let message: String
    @State private var showLogin = false

    var body: some View {
        VStack(spacing: 18) {
            MorpheLogo(size: 72)
            Text(message)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
            Button("Log in or Sign up") { showLogin = true }
                .buttonStyle(.borderedProminent)
                .tint(Theme.violet)
        }
        .padding(32)
        .sheet(isPresented: $showLogin) {
            LoginView(reason: message)
        }
    }
}
