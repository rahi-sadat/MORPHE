import SwiftUI

// Used for BOTH "New Collection" and "Edit Collection".
struct CollectionFormView: View {
    let title: String
    // @Binding: the parent owns name/details; this form edits them directly.
    @Binding var name: String
    @Binding var details: String
    var onSave: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                TextField("Name (e.g. Dream Kitchen)", text: $name)
                TextField("Description", text: $details, axis: .vertical)
                    .lineLimit(3...5)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave()
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
