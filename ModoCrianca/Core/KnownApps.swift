import Foundation

/// Categorias usadas para agrupar o catálogo na tela dos pais.
enum AppCategory: String, CaseIterable, Identifiable, Hashable {
    case video
    case music
    case games
    case education
    case communication
    case creativity
    case tools
    case browsers
    case system

    var id: String { rawValue }

    var title: String {
        switch self {
        case .video: return "Vídeo e streaming"
        case .music: return "Música e áudio"
        case .games: return "Jogos"
        case .education: return "Educação"
        case .communication: return "Comunicação e redes"
        case .creativity: return "Criatividade e vídeo"
        case .tools: return "Produtividade e arquivos"
        case .browsers: return "Navegadores"
        case .system: return "Apps da Apple"
        }
    }

    var symbolName: String {
        switch self {
        case .video: return "play.rectangle.fill"
        case .music: return "music.note"
        case .games: return "gamecontroller.fill"
        case .education: return "graduationcap.fill"
        case .communication: return "bubble.left.and.bubble.right.fill"
        case .creativity: return "paintpalette.fill"
        case .tools: return "folder.fill"
        case .browsers: return "globe"
        case .system: return "square.grid.2x2.fill"
        }
    }
}

/// Uma entrada do catálogo: o app e a categoria a que pertence.
struct CatalogEntry: Identifiable {
    let app: AllowedApp
    let category: AppCategory

    var id: UUID { app.id }
}

/// Catálogo de apps conhecidos com seus esquemas de URL.
///
/// Limitação da plataforma: não existe API pública para listar os apps
/// instalados no iPad (isso só é possível com o framework `Family Controls`,
/// que exige um entitlement aprovado pela Apple e conta paga). Por isso o
/// catálogo é fixo, e os pais também podem adicionar um app personalizado
/// ou usar um atalho do app Atalhos para abrir apps sem esquema.
enum KnownApps {
    /// Todas as entradas do catálogo, agrupáveis por `category`.
    static let all: [CatalogEntry] = {
        var entries: [CatalogEntry] = []
        entries += video
        entries += music
        entries += games
        entries += education
        entries += communication
        entries += creativity
        entries += tools
        entries += browsers
        entries += system
        return entries
    }()

    /// Lista simples (sem categoria), mantida para compatibilidade.
    static var catalog: [AllowedApp] { all.map(\.app) }

    /// Esquemas usados no Info.plist para quem quiser usar `canOpenURL`.
    static var querySchemes: [String] {
        catalog.map(\.normalizedScheme).filter { $0 != "https" }
    }

    // MARK: - Categorias

    private static let video: [CatalogEntry] = [
        entry("YouTube", "youtube", "play.rectangle.fill", "#FF3B30", .video),
        entry("YouTube Kids", "youtubekids", "play.square.stack.fill", "#FF5C5C", .video),
        entry("Netflix", "nflx", "play.tv.fill", "#E50914", .video),
        entry("Disney+", "disneyplus", "sparkles.tv", "#113CCF", .video),
        entry("Prime Video", "aiv", "play.rectangle.on.rectangle.fill", "#00A8E1", .video),
        entry("Max", "hbomax", "tv.fill", "#5B2AE8", .video),
        entry("Globoplay", "globoplay", "play.tv.fill", "#E51A2D", .video),
        entry("Paramount+", "paramountplus", "play.rectangle.fill", "#0064FF", .video),
        entry("Apple TV", "videos", "play.tv.fill", "#1C1C1E", .video),
        entry("Twitch", "twitch", "video.fill", "#9146FF", .video),
        entry("Crunchyroll", "crunchyroll", "film.fill", "#F47521", .video),
        entry("Vimeo", "vimeo", "video.fill", "#1AB7EA", .video)
    ]

    private static let music: [CatalogEntry] = [
        entry("Spotify", "spotify", "music.note", "#1DB954", .music),
        entry("Spotify Kids", "spotifykids", "music.note", "#1DB954", .music),
        entry("Deezer", "deezer", "music.note.list", "#A238FF", .music),
        entry("Música", "music", "music.note.list", "#FA2D48", .music),
        entry("SoundCloud", "soundcloud", "waveform", "#FF5500", .music),
        entry("Podcasts", "podcasts", "mic.fill", "#9B4CE0", .music),
        entry("TIDAL", "tidal", "waveform", "#000000", .music),
        entry("Shazam", "shazam", "dot.radiowaves.left.and.right", "#0088FF", .music)
    ]

    private static let games: [CatalogEntry] = [
        entry("Roblox", "roblox", "cube.fill", "#E2231A", .games),
        entry("Minecraft", "minecraft", "square.grid.3x3.fill", "#62B47A", .games),
        entry("Among Us", "amongus", "person.fill", "#C51111", .games),
        entry("Brawl Stars", "brawlstars", "star.fill", "#F5A623", .games),
        entry("Clash Royale", "clashroyale", "crown.fill", "#2C7BE5", .games),
        entry("Clash of Clans", "clashofclans", "shield.fill", "#E6A117", .games),
        entry("Free Fire", "freefire", "flame.fill", "#FF6A00", .games),
        entry("PUBG Mobile", "pubg", "scope", "#F2A900", .games),
        entry("Genshin Impact", "genshinimpact", "sparkles", "#4A7BD8", .games),
        entry("Geometry Dash", "geometrydash", "square.fill", "#00A8FF", .games),
        entry("Stardew Valley", "stardewvalley", "leaf.fill", "#8B5E3C", .games),
        entry("Terraria", "terraria", "tree.fill", "#3DA35D", .games),
        entry("Monument Valley", "monumentvalley", "building.columns.fill", "#5E5CE6", .games),
        entry("Pou", "pou", "face.smiling", "#8B5E3C", .games)
    ]

    private static let education: [CatalogEntry] = [
        entry("Khan Academy", "khanacademy", "graduationcap.fill", "#14BF96", .education),
        entry("Khan Academy Kids", "khanacademykids", "graduationcap.fill", "#14BF96", .education),
        entry("Duolingo", "duolingo", "character.book.closed.fill", "#58CC02", .education),
        entry("Google Sala de Aula", "googleclassroom", "person.3.fill", "#0F9D58", .education),
        entry("Kahoot!", "kahoot", "questionmark.circle.fill", "#46178F", .education),
        entry("Quizlet", "quizlet", "rectangle.on.rectangle.fill", "#4255FF", .education),
        entry("Brainly", "brainly", "lightbulb.fill", "#14BA6D", .education),
        entry("Photomath", "photomath", "function", "#D92B2B", .education),
        entry("IXL", "ixl", "pencil.and.ruler.fill", "#2E7D32", .education),
        entry("Seesaw", "seesaw", "person.2.fill", "#F08A24", .education),
        entry("ClassDojo", "classdojo", "person.3.fill", "#25B08B", .education),
        entry("Desmos", "desmos", "function", "#2E7D32", .education),
        entry("GeoGebra", "geogebra", "ruler.fill", "#5C6BC0", .education),
        entry("Wolfram Alpha", "wolframalpha", "function", "#DD1100", .education),
        entry("Lingokids", "lingokids", "character.textbox", "#F6A623", .education),
        entry("ABCmouse", "abcmouse", "character.book.closed.fill", "#00A4E4", .education),
        entry("ScratchJr", "scratchjr", "puzzlepiece.fill", "#F5A623", .education),
        entry("TED", "ted", "play.circle.fill", "#E62B1E", .education),
        entry("Wikipedia", "wikipedia", "book.closed.fill", "#000000", .education)
    ]

    private static let communication: [CatalogEntry] = [
        entry("WhatsApp", "whatsapp", "message.fill", "#25D366", .communication),
        entry("Telegram", "tg", "paperplane.fill", "#229ED9", .communication),
        entry("Instagram", "instagram", "camera.fill", "#E1306C", .communication),
        entry("Facebook", "fb", "f.circle.fill", "#1877F2", .communication),
        entry("Messenger", "fb-messenger", "bubble.left.fill", "#0084FF", .communication),
        entry("Snapchat", "snapchat", "ghost.fill", "#FFFC00", .communication),
        entry("Discord", "discord", "gamecontroller.fill", "#5865F2", .communication),
        entry("TikTok", "snssdk1233", "music.note", "#000000", .communication),
        entry("Twitter / X", "twitter", "at", "#000000", .communication),
        entry("Pinterest", "pinterest", "pin.fill", "#E60023", .communication),
        entry("Reddit", "reddit", "bubble.left.and.bubble.right.fill", "#FF4500", .communication),
        entry("LinkedIn", "linkedin", "briefcase.fill", "#0A66C2", .communication),
        entry("Zoom", "zoomus", "video.fill", "#2D8CFF", .communication),
        entry("Google Meet", "gmeet", "video.fill", "#00897B", .communication),
        entry("Microsoft Teams", "msteams", "person.2.fill", "#6264A7", .communication),
        entry("Skype", "skype", "phone.fill", "#00AFF0", .communication),
        entry("Slack", "slack", "number", "#4A154B", .communication),
        entry("Gmail", "googlegmail", "envelope.fill", "#EA4335", .communication),
        entry("Outlook", "ms-outlook", "envelope.fill", "#0078D4", .communication)
    ]

    private static let creativity: [CatalogEntry] = [
        entry("Procreate", "procreate", "paintbrush.pointed.fill", "#8E8E93", .creativity),
        entry("Procreate Pocket", "procreatepocket", "paintbrush.pointed.fill", "#8E8E93", .creativity),
        entry("Sketchbook", "sketchbook", "paintbrush.fill", "#00B2A9", .creativity),
        entry("Tayasui Sketches", "sketches", "pencil.and.outline", "#FF6B6B", .creativity),
        entry("Concepts", "concepts", "pencil.and.ruler.fill", "#5E5CE6", .creativity),
        entry("Canva", "canva", "photo.on.rectangle.angled", "#00C4CC", .creativity),
        entry("GoodNotes", "goodnotes", "note.text", "#4B8BF5", .creativity),
        entry("Notability", "notability", "square.and.pencil", "#3B7DDD", .creativity),
        entry("GarageBand", "garageband", "music.note", "#FF6A00", .creativity),
        entry("iMovie", "imovie", "film.fill", "#E5484D", .creativity),
        entry("Keynote", "keynote", "rectangle.on.rectangle.angled", "#1E8EFF", .creativity),
        entry("Pages", "pages", "doc.richtext.fill", "#F5A623", .creativity),
        entry("Numbers", "numbers", "chart.bar.fill", "#30A46C", .creativity),
        entry("Stop Motion Studio", "stopmotion", "video.fill", "#E5484D", .creativity),
        entry("LumaFusion", "lumafusion", "film.fill", "#1C1C1E", .creativity)
    ]

    private static let tools: [CatalogEntry] = [
        entry("Google Drive", "googledrive", "folder.fill", "#0F9D58", .tools),
        entry("Google Docs", "googledocs", "doc.text.fill", "#4285F4", .tools),
        entry("Google Planilhas", "googlesheets", "tablecells.fill", "#0F9D58", .tools),
        entry("Google Apresentações", "googleslides", "rectangle.on.rectangle.fill", "#F4B400", .tools),
        entry("Google Keep", "comgooglekeep", "note.text", "#F4B400", .tools),
        entry("Google Fotos", "googlephotos", "photo.stack.fill", "#4285F4", .tools),
        entry("Google Maps", "comgooglemaps", "map.fill", "#34A853", .tools),
        entry("Google", "googleapp", "magnifyingglass", "#4285F4", .tools),
        entry("Google Tradutor", "googletranslate", "character.textbox", "#4285F4", .tools),
        entry("Dropbox", "dbapi-2", "folder.fill", "#0061FF", .tools),
        entry("OneDrive", "ms-onedrive", "cloud.fill", "#0078D4", .tools),
        entry("Notion", "notion", "square.grid.2x2.fill", "#000000", .tools),
        entry("Trello", "trello", "rectangle.3.group.fill", "#0079BF", .tools),
        entry("Todoist", "todoist", "checklist", "#E44332", .tools),
        entry("Kindle", "kindle", "book.fill", "#232F3E", .tools),
        entry("Wattpad", "wattpad", "book.fill", "#FF6122", .tools)
    ]

    private static let browsers: [CatalogEntry] = [
        entry("Safari", "https://www.apple.com", "safari.fill", "#0A84FF", .browsers),
        entry("Chrome", "googlechrome", "globe", "#4285F4", .browsers),
        entry("Firefox", "firefox", "globe", "#FF7139", .browsers),
        entry("Microsoft Edge", "microsoft-edge", "globe", "#0078D4", .browsers),
        entry("Opera", "opera-http", "globe", "#FF1B2D", .browsers),
        entry("Brave", "brave", "globe", "#FB542B", .browsers)
    ]

    private static let system: [CatalogEntry] = [
        entry("Fotos", "photos-redirect", "photo.stack.fill", "#FFB300", .system),
        entry("Livros", "ibooks", "book.fill", "#FF9500", .system),
        entry("Notas", "mobilenotes", "note.text", "#FFD60A", .system),
        entry("FaceTime", "facetime", "video.fill", "#30D158", .system),
        entry("Mensagens", "sms", "message.fill", "#30D158", .system),
        entry("Mapas", "maps", "map.fill", "#30A46C", .system),
        entry("Calendário", "calshow", "calendar", "#FF3B30", .system),
        entry("Lembretes", "x-apple-reminderkit", "list.bullet", "#FF9500", .system),
        entry("Arquivos", "shareddocuments", "folder.fill", "#0A84FF", .system),
        entry("Atalhos", "shortcuts", "arrow.triangle.branch", "#5E5CE6", .system),
        entry("Ajustes", "app-settings", "gearshape.fill", "#8E8E93", .system)
    ]

    // MARK: - Helper

    private static func entry(
        _ name: String,
        _ scheme: String,
        _ symbol: String,
        _ hex: String,
        _ category: AppCategory
    ) -> CatalogEntry {
        CatalogEntry(
            app: AllowedApp(name: name, urlScheme: scheme, symbolName: symbol, tintHex: hex),
            category: category
        )
    }
}
