import SwiftUI

// MARK: - Brand Colors

extension Color {
    // Primary brand
    static let mmPrimary     = Color(hex: "#C2185B")   // Deep pink/magenta
    static let mmSecondary   = Color(hex: "#E91E8C")   // Vibrant magenta
    static let mmAccent      = Color(hex: "#FF6B9D")   // Soft rose

    // Status colors
    static let mmAccepted    = Color(hex: "#27AE60")   // Emerald green
    static let mmDeclined    = Color(hex: "#E74C3C")   // Crimson red
    static let mmPending     = Color(hex: "#95A5A6")   // Neutral gray

    // Backgrounds
    static let mmBackground  = Color(hex: "#FDF0F5")   // Blush white
    static let mmCard        = Color.white
    static let mmOffline     = Color(hex: "#F39C12")   // Amber for offline banner

    // Text
    static let mmTextPrimary   = Color(hex: "#2C3E50")
    static let mmTextSecondary = Color(hex: "#7F8C8D")

    // Gradient pair
    static let mmGradientStart = Color(hex: "#C2185B")
    static let mmGradientEnd   = Color(hex: "#E91E8C")
}

// MARK: - Hex Color Initializer

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
