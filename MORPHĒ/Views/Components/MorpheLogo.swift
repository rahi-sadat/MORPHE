import SwiftUI

// The MORPHĒ logo: two photo panels (mountain sunrise + clouds) folded into an "M",
// with a star of inspiration. It is an image in Assets.xcassets named "MorpheMark"
// (🖐 MANUAL step A7 adds it).
struct MorpheLogo: View {
    var size: CGFloat = 96

    var body: some View {
        Image("MorpheMark")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: size * 0.225, style: .continuous))
            .shadow(color: Theme.violet.opacity(0.35), radius: size * 0.12, y: size * 0.06)
    }
}

// Name + tagline
struct MorpheWordmark: View {
    var body: some View {
        VStack(spacing: 6) {
            Text("MORPHĒ")
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .tracking(6)
            Text("COLLECT · INSPIRE · CREATE")
                .font(.caption.weight(.semibold))
                .tracking(3)
                .foregroundStyle(.secondary)
        }
    }
}
