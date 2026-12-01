import SwiftUI

struct SavedView: View {
    @EnvironmentObject var auth: AuthViewModel
    @EnvironmentObject var library: LibraryViewModel

    var body: some View {
        NavigationStack {
            Group {
                if !auth.isLoggedIn {
                    LoginRequiredView(message: "Log in to save your favourite photos.")
                } else if library.savedPhotos.isEmpty {
                    ContentUnavailableView("Nothing saved yet",
                                           systemImage: "heart",
                                           description: Text("Tap the heart on any photo to save it here."))
                } else {
                    ScrollView {
                        PhotoGrid(photos: library.savedPhotos, showLogin: .constant(false))
                            .padding()
                    }
                }
            }
            .navigationTitle("Saved")
            .navigationDestination(for: Photo.self) { photo in
                PhotoDetailView(photo: photo)
            }
        }
    }
}
