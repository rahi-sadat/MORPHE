import SwiftUI

struct CollectionCard: View {
    let collection: PhotoCollection

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Theme.card
                .frame(height: 150)
                .overlay {
                    if let cover = collection.coverURL, let url = URL(string: cover) {
                        AsyncImage(url: url) { image in
                            image.resizable().scaledToFill()
                        } placeholder: {
                            ProgressView()
                        }
                    } else {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            Text(collection.name)
                .font(.headline)
                .lineLimit(1)
            Text("\(collection.photos.count) photos")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
