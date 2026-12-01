import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var auth: AuthViewModel
    @EnvironmentObject var library: LibraryViewModel

    var body: some View {
        TabView {
            DiscoverView()
                .tabItem { Label("Discover", systemImage: "sparkles") }

            SavedView()
                .tabItem { Label("Saved", systemImage: "heart") }

            CollectionsView()
                .tabItem { Label("Collections", systemImage: "square.grid.2x2") }

            ProfileView()
                .tabItem { Label("Profile", systemImage: "person.crop.circle") }
        }
        .tint(Theme.violet)
        // When the user logs in/out, start or stop loading their data from Firestore.
        .onChange(of: auth.uid, initial: true) { _, newUID in
            if let newUID {
                library.start(uid: newUID)
            } else {
                library.stop()
            }
        }
    }
}
