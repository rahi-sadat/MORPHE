import Foundation
import Combine

// Loads photos for the Discover screen (curated feed or search results).
@MainActor
class FeedViewModel: ObservableObject {
    @Published var photos: [Photo] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = UnsplashAPI()
    private var page = 1
    private var currentQuery = ""      // "" = curated feed, otherwise a search
    private var canLoadMore = true

    // Start again from page 1 (new search, category tap, or pull-to-refresh)
    func loadFirstPage(query: String = "") async {
        currentQuery = query.trimmingCharacters(in: .whitespacesAndNewlines)
        page = 1
        canLoadMore = true
        isLoading = false
        await loadNextPage(replacing: true)
    }

    // Load the next 30 photos and add them to the list
    func loadNextPage(replacing: Bool = false) async {
        guard !isLoading, canLoadMore else { return }
        isLoading = true
        errorMessage = nil
        let query = currentQuery

        do {
            let newPhotos: [Photo]
            if query.isEmpty {
                newPhotos = try await api.feed(page: page)
            } else {
                newPhotos = try await api.search(query, page: page)
            }

            // If the user started a different search meanwhile, ignore this old result
            guard query == currentQuery else { return }

            if replacing {
                photos = newPhotos
            } else {
                let existingIDs = Set(photos.map { $0.id })
                photos += newPhotos.filter { !existingIDs.contains($0.id) }
            }
            canLoadMore = !newPhotos.isEmpty
            page += 1
        } catch {
            guard query == currentQuery else { return }
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    // Infinite scroll: when one of the last photos appears, load more
    func loadMoreIfNeeded(current photo: Photo) async {
        guard let index = photos.firstIndex(where: { $0.id == photo.id }) else { return }
        if index >= photos.count - 4 {
            await loadNextPage()
        }
    }
}
