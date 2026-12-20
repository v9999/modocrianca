import Combine
import Foundation
import UIKit

/// Acesso Guiado e Modo App Único.
///
/// O iPadOS **não** deixa um app comum impedir o botão Início. Quem prende o
/// aparelho em um único app é o Acesso Guiado, e existem dois caminhos:
///
/// 1. **Manual (funciona em qualquer iPad):** o adulto liga o Acesso Guiado em
///    Ajustes e dá três cliques no botão Início com este app aberto.
/// 2. **Automático (`requestGuidedAccessSession`):** só funciona em iPad
///    **supervisionado** (escola/empresa, via MDM ou Apple Configurator) e
///    habilitado para Modo App Único pelo perfil. Em iPad pessoal a Apple
///    recusa e o callback devolve `false`; aí o app explica o caminho manual
///    e não tenta de novo.
final class GuidedAccessController: ObservableObject {
    private static let unsupportedKey = "guidedAccess.autoUnsupported"

    /// Ligado em Ajustes › Acessibilidade › Acesso Guiado.
    @Published private(set) var isEnabled: Bool
    /// Sessão aberta por este app (só em iPad supervisionado).
    @Published private(set) var isSessionActive = false
    /// O iPad já recusou o modo automático alguma vez.
    @Published private(set) var autoUnsupported: Bool

    private var observer: NSObjectProtocol?

    init() {
        self.isEnabled = UIAccessibility.isGuidedAccessEnabled
        self.autoUnsupported = UserDefaults.standard.bool(forKey: Self.unsupportedKey)

        observer = NotificationCenter.default.addObserver(
            forName: UIAccessibility.guidedAccessStatusDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.refresh()
        }
    }

    deinit {
        if let observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    func refresh() {
        let enabled = UIAccessibility.isGuidedAccessEnabled
        if isEnabled != enabled {
            isEnabled = enabled
        }
    }

    /// Pede ao sistema para prender o app (iPad supervisionado).
    ///
    /// Se o aparelho não aceitar, marca `autoUnsupported` para não repetir a
    /// tentativa e chama o callback com `false`.
    func requestStart(completion: @escaping (Bool) -> Void) {
        guard !autoUnsupported else {
            completion(false)
            return
        }

        UIAccessibility.requestGuidedAccessSession(enabled: true) { [weak self] success in
            DispatchQueue.main.async {
                guard let self else {
                    completion(success)
                    return
                }
                self.isSessionActive = success
                if !success {
                    self.autoUnsupported = true
                    UserDefaults.standard.set(true, forKey: Self.unsupportedKey)
                }
                completion(success)
            }
        }
    }

    /// Encerra a sessão automática, se foi este app que a abriu.
    func requestEnd(completion: ((Bool) -> Void)? = nil) {
        guard isSessionActive else {
            completion?(true)
            return
        }
        isSessionActive = false
        UIAccessibility.requestGuidedAccessSession(enabled: false) { success in
            DispatchQueue.main.async { completion?(success) }
        }
    }

    /// Esquece a recusa anterior (útil depois de supervisionar o iPad).
    func resetAutoDetection() {
        autoUnsupported = false
        UserDefaults.standard.removeObject(forKey: Self.unsupportedKey)
    }
}
