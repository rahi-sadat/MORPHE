import SwiftUI

// One photo tile in the grid
struct PhotoCard: View {
    let photo: Photo
    @State private var uiImage: UIImage?

    var body: some View {
        // Show the photo's main colour first, so the grid never "jumps"
        Color(hex: photo.color ?? "#DDDDDD")
            .aspectRatio(photo.aspectRatio, contentMode: .fit)
            .overlay {
                if let uiImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .transition(.opacity)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .task(id: photo.id) {
                guard uiImage == nil else { return }
                let url = photo.gridURL ?? URL(string: photo.urls.small)
                guard let url else { return }
                if let (data, _) = try? await URLSession.shared.data(from: url),
                   let loaded = UIImage(data: data) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        uiImage = loaded
                    }
                }
            }
    }
}
