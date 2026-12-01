import SwiftUI
import FirebaseCore

@main
struct MorpheApp: App {
    // @StateObject: the App CREATES and OWNS these objects. They live as long as the app.
    @StateObject private var auth = AuthViewModel()
    @StateObject private var library = LibraryViewModel()

    // @State: simple value owned by this view (show splash or not).
    @State private var showSplash = true

    init() {
        FirebaseApp.configure()   // connect to Firebase (reads GoogleService-Info.plist)
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                MainTabView()

                if showSplash {
                    SplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            // @EnvironmentObject: share these objects with EVERY screen below.
            .environmentObject(auth)
            .environmentObject(library)
            .task {
                try? await Task.sleep(for: .seconds(1.4))
                withAnimation(.easeOut(duration: 0.4)) { showSplash = false }
            }
        }
    }
}
