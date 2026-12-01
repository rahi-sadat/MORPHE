import SwiftUI

// Two-column "board" layout. Each photo goes into the shorter column,
// so photos of different shapes fit together nicely.
struct PhotoGrid: View {
    let photos: [Photo]
    @Binding var showLogin: Bool                 // set to true when a guest taps a photo
    var onPhotoAppear: (Photo) -> Void = { _ in }

    @EnvironmentObject var auth: AuthViewModel

    private var columns: [[Photo]] {
        var result: [[Photo]] = [[], []]
        var heights: [CGFloat] = [0, 0]
        for photo in photos {
            let column = heights[0] <= heights[1] ? 0 : 1
            result[column].append(photo)
            heights[column] += 1 / photo.aspectRatio
        }
        return result
    }

    var body: some View {
        let cols = columns
        HStack(alignment: .top, spacing: 10) {
            ForEach(0..<2, id: \.self) { index in
                LazyVStack(spacing: 10) {
                    ForEach(cols[index]) { photo in
                        tile(for: photo)
                            .onAppear { onPhotoAppear(photo) }
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    // Logged in → open details. Guest → ask to log in.
    @ViewBuilder
    private func tile(for photo: Photo) -> some View {
        if auth.isLoggedIn {
            NavigationLink(value: photo) {
                PhotoCard(photo: photo)
            }
            .buttonStyle(.plain)
        } else {
            Button {
                showLogin = true
            } label: {
                PhotoCard(photo: photo)
            }
            .buttonStyle(.plain)
        }
    }
}
