import SwiftUI

// Only reachable when logged in.
struct PhotoDetailView: View {
    let photo: Photo

    @EnvironmentObject var library: LibraryViewModel

    @State private var showAddToCollection = false
    @State private var isDownloading = false
    @State private var showAlert = false
    @State private var alertText = ""

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Color(hex: photo.color ?? "#DDDDDD")
                    .aspectRatio(photo.aspectRatio, contentMode: .fit)
                    .overlay {
                        AsyncImage(url: URL(string: photo.urls.regular),
                                   transaction: Transaction(animation: .easeInOut)) { phase in
                            if let image = phase.image {
                                image.resizable().scaledToFill()
                            } else {
                                ProgressView()
                            }
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text(photo.title)
                        .font(.title3.bold())
                    Label(photo.user.name, systemImage: "camera")
                        .foregroundStyle(.secondary)
                    Text("\(photo.width) × \(photo.height) px")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                HStack(spacing: 12) {
                    actionButton(library.isSaved(photo) ? "Saved" : "Save",
                                 icon: library.isSaved(photo) ? "heart.fill" : "heart") {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            library.toggleSave(photo)
                        }
                    }
                    actionButton("Collect", icon: "folder.badge.plus") {
                        showAddToCollection = true
                    }
                    actionButton(isDownloading ? "Saving…" : "Download", icon: "arrow.down.circle") {
                        Task { await download() }
                    }
                    .disabled(isDownloading)
                }
                .sensoryFeedback(.success, trigger: library.isSaved(photo))

                if let url = URL(string: photo.user.links.html) {
                    Link("Photo by \(photo.user.name) on Unsplash", destination: url)
                        .font(.footnote)
                }
                Text("Photos from Unsplash")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }
            .padding()
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showAddToCollection) {
            AddToCollectionSheet(photo: photo)
        }
        .alert(alertText, isPresented: $showAlert) {
            Button("OK") { }
        }
    }

    private func actionButton(_ title: String, icon: String,
                              action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                    .contentTransition(.symbolEffect(.replace))
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .foregroundStyle(Theme.violet)
        }
        .buttonStyle(.plain)
    }

    private func download() async {
        isDownloading = true
        do {
            try await PhotoSaver.download(photo)
            alertText = "Saved to your Photos 📷"
        } catch {
            alertText = error.localizedDescription
        }
        isDownloading = false
        showAlert = true
    }
}
