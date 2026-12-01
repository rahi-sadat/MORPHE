import Foundation
import Combine
import FirebaseFirestore

// Everything the user stores in Cloud Firestore:
//   users/{uid}/saved/{photoId}          → saved (favourite) photos
//   users/{uid}/collections/{autoId}     → collections (full CRUD)
@MainActor
class LibraryViewModel: ObservableObject {
    @Published var savedPhotos: [Photo] = []
    @Published var collections: [PhotoCollection] = []
    @Published var errorMessage: String?

    private var db: Firestore { Firestore.firestore() }
    private var uid: String?
    private var savedListener: ListenerRegistration?
    private var collectionsListener: ListenerRegistration?

    // MARK: - Start / stop (called on login / logout)

    func start(uid: String) {
        guard self.uid != uid else { return }
        stop()
        self.uid = uid
        let userRef = db.collection("users").document(uid)

        // READ saved photos — live: the list updates by itself when data changes
        savedListener = userRef.collection("saved")
            .order(by: "savedAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, _ in
                let photos = snapshot?.documents.compactMap { try? $0.data(as: Photo.self) } ?? []
                self?.savedPhotos = photos
            }

        // READ collections — live
        collectionsListener = userRef.collection("collections")
            .order(by: "createdAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, _ in
                let items = snapshot?.documents.compactMap { try? $0.data(as: PhotoCollection.self) } ?? []
                self?.collections = items
            }
    }

    func stop() {
        savedListener?.remove()
        collectionsListener?.remove()
        savedListener = nil
        collectionsListener = nil
        uid = nil
        savedPhotos = []
        collections = []
    }

    private var userRef: DocumentReference? {
        guard let uid else { return nil }
        return db.collection("users").document(uid)
    }

    // MARK: - Saved photos

    func isSaved(_ photo: Photo) -> Bool {
        savedPhotos.contains { $0.id == photo.id }
    }

    func toggleSave(_ photo: Photo) {
        guard let ref = userRef?.collection("saved").document(String(photo.id)) else { return }

        if isSaved(photo) {
            ref.delete()                                   // DELETE
        } else {
            do {
                var data = try Firestore.Encoder().encode(photo)
                data["savedAt"] = Date()
                ref.setData(data)                          // CREATE
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }

    // MARK: - Collections (CRUD)

    func createCollection(name: String, details: String) {         // CREATE
        guard let ref = userRef?.collection("collections") else { return }
        let newCollection = PhotoCollection(name: name, details: details)
        do {
            _ = try ref.addDocument(from: newCollection)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateCollection(_ collection: PhotoCollection) {          // UPDATE
        guard let id = collection.id,
              let ref = userRef?.collection("collections").document(id) else { return }
        do {
            try ref.setData(from: collection)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteCollection(_ collection: PhotoCollection) {          // DELETE
        guard let id = collection.id else { return }
        userRef?.collection("collections").document(id).delete()
    }

    func add(_ photo: Photo, to collection: PhotoCollection) {      // UPDATE (add photo)
        var updated = collection
        guard !updated.photos.contains(where: { $0.id == photo.id }) else { return }
        updated.photos.insert(photo, at: 0)
        updateCollection(updated)
    }

    func remove(_ photo: Photo, from collection: PhotoCollection) { // UPDATE (remove photo)
        var updated = collection
        updated.photos.removeAll { $0.id == photo.id }
        updateCollection(updated)
    }
}
