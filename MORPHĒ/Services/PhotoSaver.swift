import UIKit

// Downloads a photo and saves it into the iPhone's Photos app.
enum PhotoSaver {
    static func download(_ photo: Photo) async throws {
        await UnsplashAPI().trackDownload(photo)
        guard let url = URL(string: photo.urls.full) else { throw APIError.badURL }
        let (data, _) = try await URLSession.shared.data(from: url)
        guard let image = UIImage(data: data) else { throw APIError.badImage }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
    }
}
