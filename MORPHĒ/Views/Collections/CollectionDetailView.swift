import SwiftUI

struct CollectionDetailView: View {
    let collectionID: String

    @EnvironmentObject var library: LibraryViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showEdit = false
    @State private var editName = ""
    @State private var editDetails = ""
    @State private var confirmDelete = false

    // Always read the latest version (it updates live from Firestore)
    private var collection: PhotoCollection? {
        library.collections.first { $0.id == collectionID }
    }

    var body: some View {
        ScrollView {
            if let collection {
                VStack(alignment: .leading, spacing: 16) {
                    if !collection.details.isEmpty {
                        Text(collection.details)
                            .foregroundStyle(.secondary)
                    }
                    if collection.photos.isEmpty {
                        ContentUnavailableView("Empty collection",
                                               systemImage: "photo",
                                               description: Text("Open any photo and tap Collect to add it here."))
                    } else {
                        PhotoGrid(photos: collection.photos, showLogin: .constant(false))
                    }
                }
                .padding()
            }
        }
        .navigationTitle(collection?.name ?? "Collection")
        .toolbar {
            Menu {
                Button {
                    startEditing()
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                Button(role: .destructive) {
                    confirmDelete = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
            }
        }
        .sheet(isPresented: $showEdit) {
            CollectionFormView(title: "Edit Collection", name: $editName, details: $editDetails) {
                guard var updated = collection else { return }
                updated.name = editName
                updated.details = editDetails
                library.updateCollection(updated)          // UPDATE
            }
        }
        .confirmationDialog("Delete this collection?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                if let collection {
                    library.deleteCollection(collection)  // DELETE
                }
                dismiss()
            }
        }
    }

    private func startEditing() {
        editName = collection?.name ?? ""
        editDetails = collection?.details ?? ""
        showEdit = true
    }
}
