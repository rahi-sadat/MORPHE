import SwiftUI

struct SplashView: View {
    @State private var appear = false

    var body: some View {
        VStack(spacing: 20) {
            MorpheLogo(size: 110)
                .scaleEffect(appear ? 1 : 0.7)
            MorpheWordmark()
            Text("Ideas take shape.")
                .font(.subheadline)
                .italic()
                .foregroundStyle(.secondary)
        }
        .opacity(appear ? 1 : 0)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.background)
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                appear = true
            }
        }
    }
}
