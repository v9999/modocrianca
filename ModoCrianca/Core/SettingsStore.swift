import Combine
import Foundation

/// Fonte única de verdade das configurações.
///
/// Toda mutação passa por `update`, que grava em disco imediatamente.
/// Isso evita o clássico problema de `didSet` não disparar em propriedades
/// publicadas e garante que nada se perca se o app for encerrado pelo sistema.
final class SettingsStore: ObservableObject {
    private static let storageKey = "parental.settings.v1"

    private let defaults: UserDefaults
    @Published private(set) var settings: ParentalSettings

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.storageKey),
           let decoded = try? JSONDecoder().decode(ParentalSettings.self, from: data) {
            self.settings = decoded
        } else {
            self.settings = ParentalSettings()
        }
    }

    func update(_ mutate: (inout ParentalSettings) -> Void) {
        var copy = settings
        mutate(&copy)
        guard copy != settings else { return }
        settings = copy
        persist()
    }

    func resetToDefaults() {
        settings = ParentalSettings()
        persist()
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(settings) else { return }
        defaults.set(data, forKey: Self.storageKey)
    }
}
