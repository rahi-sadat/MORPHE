import Foundation
import FirebaseFirestore

// A user's collection (like a board). Stored in Firestore.
struct PhotoCollection: Codable, Identifiable {
    @DocumentID var id: String?     // Firestore fills this with the document ID
    var name: String
    var details: String
    var photos: [Photo]
    var createdAt: Date

    init(name: String, details: String) {
        self.name = name
        self.details = details
        self.photos = []
        self.createdAt = Date()
    }

    // The first photo is used as the cover image
    var coverURL: String? {
        photos.first?.urls.small
    }
}
