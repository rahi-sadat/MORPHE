import SwiftUI

// Shows loading spinner / error / "no results" under the feed.
struct FeedStatusView: View {
    // @ObservedObject: the feed is OWNED by DiscoverView (@StateObject).
    // This child view only WATCHES it and redraws when it changes.
    @ObservedObject var feed: FeedViewModel

    var body: some View {
        Group {
            if feed.isLoading {
                ProgressView()
                    .padding()
            } else if let error = feed.errorMessage {
                VStack(spacing: 8) {
                    Text(error)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                    Button("Try again") {
                        Task { await feed.loadNextPage() }
                    }
                }
                .padding()
            } else if feed.photos.isEmpty {
                Text("No photos found.")
                    .foregroundStyle(.secondary)
                    .padding()
            }
        }
    }
}
