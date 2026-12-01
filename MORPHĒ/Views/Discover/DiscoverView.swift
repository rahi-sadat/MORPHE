import SwiftUI

struct DiscoverView: View {
    // @StateObject: this screen CREATES and OWNS the feed.
    @StateObject private var feed = FeedViewModel()

    // @State: simple values that belong only to this screen
    @State private var searchText = ""
    @State private var selectedCategory: String?
    @State private var showLogin = false

    private let categories = ["Nature", "Architecture", "Travel", "Minimal",
                              "Food", "Art", "Fashion", "Animals"]

    var body: some View {
        // NavigationStack: lets us push the Details screen
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 12) {
                        MorpheLogo(size: 44)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("MORPHĒ")
                                .font(.system(size: 22, weight: .heavy, design: .rounded))
                                .tracking(3)
                            Text("COLLECT · INSPIRE · CREATE")
                                .font(.caption2.weight(.semibold))
                                .tracking(1.5)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                    }
                    .padding(.top, 8)

                    // $searchText passes a BINDING to the child view
                    SearchBar(text: $searchText) {
                        selectedCategory = nil
                        search(searchText)
                    }

                    categoryChips

                    PhotoGrid(photos: feed.photos, showLogin: $showLogin) { photo in
                        Task { await feed.loadMoreIfNeeded(current: photo) }
                    }

                    FeedStatusView(feed: feed)
                }
                .padding(.horizontal)
            }
            .toolbar(.hidden, for: .navigationBar)
            // Where NavigationLink(value: photo) goes
            .navigationDestination(for: Photo.self) { photo in
                PhotoDetailView(photo: photo)
            }
            .refreshable {
                await feed.loadFirstPage(query: searchText)
            }
            .task {
                if feed.photos.isEmpty {
                    await feed.loadFirstPage()
                }
            }
            .sheet(isPresented: $showLogin) {
                LoginView(reason: "Log in to see details, download photos and build collections.")
            }
        }
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { category in
                    let isSelected = selectedCategory == category
                    Button(category) {
                        selectedCategory = isSelected ? nil : category
                        searchText = selectedCategory ?? ""
                        search(searchText)
                    }
                    .font(.subheadline.weight(.medium))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(isSelected ? AnyShapeStyle(Theme.gradient) : AnyShapeStyle(Theme.card),
                                in: Capsule())
                    .foregroundStyle(isSelected ? Color.white : Color.primary)
                }
            }
        }
    }

    private func search(_ text: String) {
        Task { await feed.loadFirstPage(query: text) }
    }
}
