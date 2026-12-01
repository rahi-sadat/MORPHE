import Foundation

// One photo from the Unsplash API.
// Codable = it can be decoded from JSON AND saved to / read from Firestore.
// Hashable = it can be used with NavigationLink(value:).
struct Photo: Codable, Identifiable, Hashable {
    let id: String
    let width: Int
    let height: Int
    let color: String?              // the photo's main colour, e.g. "#60544D"
    let altDescription: String?
    let urls: PhotoURLs
    let user: Photographer
    let links: PhotoLinks

    // The JSON uses snake_case names. CodingKeys maps them to our Swift names.
    enum CodingKeys: String, CodingKey {
        case id, width, height, color, urls, user, links
        case altDescription = "alt_description"
    }

    // width ÷ height, used so the grid knows each photo's shape before it loads
    var aspectRatio: CGFloat {
        CGFloat(width) / CGFloat(max(height, 1))
    }

    // Grid image: ask Unsplash for a 600 px wide version (sharp but light)
    var gridURL: URL? {
        URL(string: urls.raw + "&w=600&q=75&fm=jpg&fit=max")
    }

    var title: String {
        guard let altDescription, !altDescription.isEmpty else { return "Untitled photo" }
        return altDescription.prefix(1).uppercased() + altDescription.dropFirst()
    }
}

// The same photo in different sizes (each one is an image URL)
struct PhotoURLs: Codable, Hashable {
    let raw: String       // base URL, we add our own size (grid)
    let full: String      // biggest → Download
    let regular: String   // 1080 px wide → Details screen
    let small: String     // 400 px wide → collection covers
}

// Who took the photo
struct Photographer: Codable, Hashable {
    let name: String
    let links: ProfileLinks
}

struct ProfileLinks: Codable, Hashable {
    let html: String      // photographer's page on Unsplash
}

struct PhotoLinks: Codable, Hashable {
    let html: String
    let downloadLocation: String   // we "ping" this when the user downloads

    enum CodingKeys: String, CodingKey {
        case html
        case downloadLocation = "download_location"
    }
}

// Search results come wrapped: { "total": 133, "results": [ ... ] }
struct SearchResponse: Codable {
    let total: Int
    let results: [Photo]
}
