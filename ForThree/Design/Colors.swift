import SwiftUI

extension Color {
    static let brandOrange     = Color(hex: "FF793B")
    static let brandOrangeSoft = Color(hex: "FFD4BB")
    static let forestGreen     = Color(hex: "3D7A5C")
    static let skyBlue         = Color(hex: "5B9BD5")
    static let sandBeige       = Color(hex: "F5EFE3")
    static let textPrimary     = Color(hex: "1C1C1E")
    static let textSecondary   = Color(hex: "6C6C70")
    static let bgBase          = Color(hex: "FAFAF8")
    static let divider         = Color(hex: "E5E5EA")
}

extension ShapeStyle where Self == Color {
    static var brandOrange: Color { .brandOrange }
    static var brandOrangeSoft: Color { .brandOrangeSoft }
    static var forestGreen: Color { .forestGreen }
    static var skyBlue: Color { .skyBlue }
    static var sandBeige: Color { .sandBeige }
    static var textPrimary: Color { .textPrimary }
    static var textSecondary: Color { .textSecondary }
    static var bgBase: Color { .bgBase }
    static var divider: Color { .divider }
}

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
