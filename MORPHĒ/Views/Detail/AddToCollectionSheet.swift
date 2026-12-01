import SwiftUI

// Pick which collections this photo belongs to (tap to add / remove).
struct AddToCollectionSheet: View {
    let photo: Photo

    @EnvironmentObject var library: LibraryViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showNewForm = false
    @State private var newName = ""
    @State private var newDetails = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        showNewForm = true
                    } label: {
                        Label("New collection", systemImage: "plus")
                    }
                }

                Section("Your collections") {
                    if library.collections.isEmpty {
                        Text("No collections yet")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(library.collections) { collection in
                        let isAdded = collection.photos.contains { $0.id == photo.id }
                        Button {
                            if isAdded {
                                library.remove(photo, from: collection)
                            } else {
                                library.add(photo, to: collection)
                            }
                        } label: {
                            HStack {
                                Text(collection.name)
                                Spacer()
                                Image(systemName: isAdded ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(isAdded ? Theme.violet : Color.secondary)
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                }
            }
            .navigationTitle("Add to collection")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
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
        .presentationDetents([.medium, .large])
    }
}
