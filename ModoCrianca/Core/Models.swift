import Foundation

/// Um app que a criança pode abrir a partir do "modo criança".
struct AllowedApp: Identifiable, Codable, Hashable {
    var id: UUID
    var name: String
    /// Esquema de URL sem "://" ou já completo. Ex.: "youtube" ou "nflx://".
    var urlScheme: String
    var symbolName: String
    var tintHex: String

    init(
        id: UUID = UUID(),
        name: String,
        urlScheme: String,
        symbolName: String = "app.fill",
        tintHex: String = "#4C7CF3"
    ) {
        self.id = id
        self.name = name
        self.urlScheme = urlScheme
        self.symbolName = symbolName
        self.tintHex = tintHex
    }

    /// URL pronta para `UIApplication.open`.
    var url: URL? {
        let trimmed = urlScheme.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if trimmed.contains("://") {
            return URL(string: trimmed)
        }
        return URL(string: "\(trimmed)://")
    }

    /// Chave normalizada, usada para evitar duplicatas no catálogo.
    ///
    /// "youtube://" e "youtube" viram "youtube"; endereços completos como
    /// "https://www.apple.com" viram só o esquema ("https"). Atalhos
    /// (`shortcuts://run-shortcut?name=...`) mantêm o nome inteiro, porque
    /// todos usam o mesmo esquema e precisam continuar distintos.
    var normalizedScheme: String {
        let trimmed = urlScheme
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()
        if trimmed.hasPrefix("shortcuts://") { return trimmed }
        let unified = trimmed.replacingOccurrences(of: "://", with: "/")
        return unified.components(separatedBy: "/").first ?? unified
    }
}

/// Configurações definidas pelos pais. Persistidas em UserDefaults como JSON.
struct ParentalSettings: Codable, Equatable {
    /// Apps liberados na tela da criança.
    var allowedApps: [AllowedApp] = []
    /// Teto de volume do sistema, de 0 a 1.
    var volumeCap: Float = 0.35
    /// Limite diário em minutos. 0 significa "sem limite".
    var dailyLimitMinutes: Int = 0
    /// Exige a senha parental ao voltar para o app durante o modo criança.
    var lockOnBackground: Bool = true
    /// Permite usar Face ID / Touch ID no lugar da senha.
    var biometricsEnabled: Bool = true
}
