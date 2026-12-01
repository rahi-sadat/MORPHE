import SwiftUI

struct CollectionsView: View {
    @EnvironmentObject var auth: AuthViewModel
    @EnvironmentObject var library: LibraryViewModel

    @State private var showNewForm = false
    @State private var newName = ""
    @State private var newDetails = ""

    private let columns = [GridItem(.flexible(), spacing: 12),
                           GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            Group {
                if !auth.isLoggedIn {
                    LoginRequiredView(message: "Log in to create and manage your collections.")
                } else if library.collections.isEmpty {
                    ContentUnavailableView("No collections yet",
                                           systemImage: "square.grid.2x2",
                                           description: Text("Tap + to create your first collection."))
                } else {
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(library.collections) { collection in
                                NavigationLink {
                                    CollectionDetailView(collectionID: collection.id ?? "")
                                } label: {
                                    CollectionCard(collection: collection)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {   // long-press → delete
                                    Button(role: .destructive) {
                                        library.deleteCollection(collection)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Collections")
            .navigationDestination(for: Photo.self) { photo in
                PhotoDetailView(photo: photo)
            }
            .toolbar {
                if auth.isLoggedIn {
                    Button {
                        showNewForm = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showNewForm) {
                CollectionFormView(title: "New Collection", name: $newName, details: $newDetails) {
                    library.createCollection(name: newName, details: newDetails)
                    newName = ""
                    newDetails = ""
                }
            }
        }
    }
}
