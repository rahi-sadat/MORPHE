import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var auth: AuthViewModel
    @EnvironmentObject var library: LibraryViewModel

    var body: some View {
        NavigationStack {
            Group {
                if auth.isLoggedIn {
                    List {
                        Section {
                            HStack(spacing: 16) {
                                MorpheLogo(size: 56)
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(auth.email ?? "MORPHĒ user")
                                        .font(.headline)
                                    Text("Ideas take shape.")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .padding(.vertical, 6)
                        }

                        Section("Your library") {
                            LabeledContent("Saved photos", value: "\(library.savedPhotos.count)")
                            LabeledContent("Collections", value: "\(library.collections.count)")
                        }

                        Section {
                            Button("Log out", role: .destructive) {
                                auth.signOut()
                            }
                        }

                        Section {
                            Text("Photos from Unsplash")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                } else {
                    LoginRequiredView(message: "Log in to see your profile.")
                }
            }
            .navigationTitle("Profile")
        }
    }
}
