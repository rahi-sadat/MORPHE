import SwiftUI

struct SearchBar: View {
    // @Binding: this view does NOT own the text. It reads and writes
    // the parent's @State (DiscoverView.searchText).
    @Binding var text: String
    var onSubmit: () -> Void

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)

            TextField("Search ideas…", text: $text)
                .submitLabel(.search)
                .autocorrectionDisabled()
                .onSubmit(onSubmit)

            if !text.isEmpty {
                Button {
                    text = ""
                    onSubmit()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .morpheField()
    }
}
