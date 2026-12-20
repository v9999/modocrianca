import SwiftUI

enum Theme {
    static let accent = Color(hex: "#4C7CF3") ?? .blue
    static let danger = Color(hex: "#E5484D") ?? .red
    static let success = Color(hex: "#30A46C") ?? .green

    static let kidGradient = LinearGradient(
        colors: [Color(hex: "#EAF2FF") ?? .white, Color(hex: "#F7EFFF") ?? .white],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let parentGradient = LinearGradient(
        colors: [Color(hex: "#F7F9FC") ?? .white, Color(hex: "#EEF3FB") ?? .white],
        startPoint: .top,
        endPoint: .bottom
    )

    static let cardRadius: CGFloat = 26
}

extension Color {
    /// Cria uma cor a partir de "#RRGGBB". Retorna nil se o formato for inválido.
    init?(hex: String) {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") { value.removeFirst() }
        guard value.count == 6, let rgb = UInt32(value, radix: 16) else { return nil }
        self.init(
            .sRGB,
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255,
            opacity: 1
        )
    }
}

extension View {
    func cardStyle() -> some View {
        self
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
            )
    }
}
