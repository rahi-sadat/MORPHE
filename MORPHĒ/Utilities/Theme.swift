import SwiftUI
import UIKit

enum Theme {
    static let night = Color(hex: "#140E26")
    static let violet = Color(hex: "#6E56CF")
    static let lavender = Color(hex: "#A891EC")
    static let peach = Color(hex: "#F2B48C")

    
    static let gradient = LinearGradient(colors: [violet, lavender],
                                         startPoint: .topLeading,
                                         endPoint: .bottomTrailing)
    static let background = Color(uiColor: .systemBackground)
    static let card = Color(uiColor: .secondarySystemBackground)
}

extension Color {
    
    init(hex: String) {
        let clean = hex.replacingOccurrences(of: "#", with: "")
        let value = UInt64(clean, radix: 16) ?? 0xDDDDDD
        self.init(red: Double((value >> 16) & 0xFF) / 255,
                  green: Double((value >> 8) & 0xFF) / 255,
                  blue: Double(value & 0xFF) / 255)
    }
}

extension View {

    func morpheField() -> some View {
        self
            .padding(14)
            .background(Theme.card, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
