import Foundation

/// Catálogo de apps conhecidos com seus esquemas de URL.
///
/// Limitação da plataforma: não existe API pública para listar os apps
/// instalados. Por isso o catálogo é fixo e os pais também podem digitar
/// um esquema personalizado.
enum KnownApps {
    static let catalog: [AllowedApp] = [
        AllowedApp(name: "YouTube", urlScheme: "youtube", symbolName: "play.rectangle.fill", tintHex: "#FF3B30"),
        AllowedApp(name: "YouTube Kids", urlScheme: "youtubekids", symbolName: "play.square.stack.fill", tintHex: "#FF5C5C"),
        AllowedApp(name: "Netflix", urlScheme: "nflx", symbolName: "play.tv.fill", tintHex: "#E50914"),
        AllowedApp(name: "Disney+", urlScheme: "disneyplus", symbolName: "sparkles.tv", tintHex: "#113CCF"),
        AllowedApp(name: "Prime Video", urlScheme: "aiv", symbolName: "play.rectangle.on.rectangle.fill", tintHex: "#00A8E1"),
        AllowedApp(name: "Spotify", urlScheme: "spotify", symbolName: "music.note", tintHex: "#1DB954"),
        AllowedApp(name: "Música", urlScheme: "music", symbolName: "music.note.list", tintHex: "#FA2D48"),
        AllowedApp(name: "Safari", urlScheme: "https://www.apple.com", symbolName: "safari.fill", tintHex: "#0A84FF"),
        AllowedApp(name: "Fotos", urlScheme: "photos-redirect", symbolName: "photo.stack.fill", tintHex: "#FFB300"),
        AllowedApp(name: "Livros", urlScheme: "ibooks", symbolName: "book.fill", tintHex: "#FF9500"),
        AllowedApp(name: "Notas", urlScheme: "mobilenotes", symbolName: "note.text", tintHex: "#FFD60A"),
        AllowedApp(name: "FaceTime", urlScheme: "facetime", symbolName: "video.fill", tintHex: "#30D158"),
        AllowedApp(name: "WhatsApp", urlScheme: "whatsapp", symbolName: "message.fill", tintHex: "#25D366"),
        AllowedApp(name: "Telegram", urlScheme: "tg", symbolName: "paperplane.fill", tintHex: "#229ED9"),
        AllowedApp(name: "Khan Academy", urlScheme: "khanacademy", symbolName: "graduationcap.fill", tintHex: "#14BF96"),
        AllowedApp(name: "Duolingo", urlScheme: "duolingo", symbolName: "character.book.closed.fill", tintHex: "#58CC02"),
        AllowedApp(name: "Roblox", urlScheme: "roblox", symbolName: "cube.fill", tintHex: "#E2231A"),
        AllowedApp(name: "Minecraft", urlScheme: "minecraft", symbolName: "square.grid.3x3.fill", tintHex: "#62B47A"),
        AllowedApp(name: "Procreate", urlScheme: "procreate", symbolName: "paintbrush.pointed.fill", tintHex: "#8E8E93"),
        AllowedApp(name: "Google Sala de Aula", urlScheme: "googleclassroom", symbolName: "person.3.fill", tintHex: "#0F9D58")
    ]

    /// Esquemas usados no Info.plist para quem quiser usar `canOpenURL`.
    static var querySchemes: [String] {
        catalog.map(\.normalizedScheme).filter { $0 != "https" }
    }
}
