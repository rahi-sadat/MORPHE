import Foundation

// Errors we can show to the user
enum APIError: LocalizedError {
    case missingKey
    case badURL
    case badResponse(Int)
    case badImage

    var errorDescription: String? {
        switch self {
        case .missingKey: return "Add your Unsplash Access Key in Secrets.swift."
        case .badURL: return "The request URL is not valid."
        case .badResponse(401): return "The Unsplash key is not valid. Check Secrets.swift."
        case .badResponse(403): return "Hourly photo limit reached. Please try again later."
        case .badResponse(let code): return "Server error (\(code)). Please try again."
        case .badImage: return "Could not read the image."
        }
    }
}

// Talks to the Unsplash REST API and returns [Photo].
struct UnsplashAPI {
    private let baseURL = "https://api.unsplash.com"

    // Feed: https://api.unsplash.com/photos?page=1&per_page=30&order_by=popular
    // The answer is a JSON ARRAY of photos: [ {...}, {...} ]
    func feed(page: Int) async throws -> [Photo] {
        let data = try await get(path: "/photos", queryItems: [
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "per_page", value: "30"),
            URLQueryItem(name: "order_by", value: "popular")
        ])
        return try JSONDecoder().decode([Photo].self, from: data)
    }

    // Search: https://api.unsplash.com/search/photos?query=nature&page=1&per_page=30
    // The answer is a JSON OBJECT: { "total": 133, "results": [ ... ] }
    func search(_ text: String, page: Int) async throws -> [Photo] {
        let data = try await get(path: "/search/photos", queryItems: [
            URLQueryItem(name: "query", value: text),
            URLQueryItem(name: "page", value: String(page)),
            URLQueryItem(name: "per_page", value: "30")
        ])
        return try JSONDecoder().decode(SearchResponse.self, from: data).results
    }

    // Unsplash asks apps to report each download (part of their API rules)
    func trackDownload(_ photo: Photo) async {
        guard let url = URL(string: photo.links.downloadLocation) else { return }
        _ = try? await send(URLRequest(url: url))
    }

    // 1. Build the URL (URLComponents safely encodes spaces, e.g. "city night")
    private func get(path: String, queryItems: [URLQueryItem]) async throws -> Data {
        var components = URLComponents(string: baseURL + path)
        components?.queryItems = queryItems
        guard let url = components?.url else { throw APIError.badURL }
        return try await send(URLRequest(url: url))
    }

    private func send(_ request: URLRequest) async throws -> Data {
        guard !Secrets.unsplashAccessKey.hasPrefix("PASTE") else { throw APIError.missingKey }

        // 2. Attach the key in the "Authorization" header
        var request = request
        request.setValue("Client-ID \(Secrets.unsplashAccessKey)", forHTTPHeaderField: "Authorization")
        request.setValue("v1", forHTTPHeaderField: "Accept-Version")

        // 3. Send it and wait for the answer (async/await)
        let (data, response) = try await URLSession.shared.data(for: request)

        // 4. Check the HTTP status code (200...299 = OK)
        if let http = response as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
            throw APIError.badResponse(http.statusCode)
        }

        // 5. Return the raw JSON data (feed/search decode it with Codable)
        return data
    }
}
