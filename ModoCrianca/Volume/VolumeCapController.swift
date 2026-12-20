import AVFoundation
import MediaPlayer
import Observation
import UIKit

/// Limita o volume do sistema enquanto o modo criança está ativo.
///
/// Como funciona: `MPVolumeView` dá acesso ao `UISlider` interno que controla o
/// volume do aparelho. Movemos esse slider para baixo sempre que o volume real
/// (observado via KVO em `AVAudioSession.outputVolume`) passa do teto.
///
/// Limites honestos desta abordagem:
/// - Só funciona com o app em primeiro plano (o iOS pausa o monitoramento fora dele).
/// - Os botões físicos de volume continuam funcionando; o teto é reaplicado
///   logo depois (KVO + verificação periódica), causando um "puxão" visível.
/// - Não existe API oficial para travar o volume do sistema.
@Observable
final class VolumeCapController {
    /// Teto atual, de 0 a 1.
    private(set) var cap: Float = 0.35
    private(set) var systemVolume: Float = 0
    private(set) var isRunning = false
    private(set) var corrections: Int = 0

    @ObservationIgnored private weak var slider: UISlider?
    @ObservationIgnored private weak var volumeView: MPVolumeView?
    @ObservationIgnored private var observation: NSKeyValueObservation?
    @ObservationIgnored private var pollTimer: Timer?
    @ObservationIgnored private var isApplying = false

    private var session: AVAudioSession { AVAudioSession.sharedInstance() }

    // MARK: - Ciclo de vida

    func start(cap: Float) {
        self.cap = min(max(cap, 0), 1)

        if isRunning {
            enforceNow()
            return
        }
        isRunning = true
        activateSession()
        systemVolume = session.outputVolume

        observation = session.observe(\.outputVolume, options: [.new]) { [weak self] session, _ in
            let value = session.outputVolume
            DispatchQueue.main.async {
                self?.handleExternalChange(value)
            }
        }

        // Rede de segurança: o KVO não dispara de forma confiável enquanto o
        // HUD de volume do sistema está na tela, então verificamos por polling.
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.enforceNow()
        }
        RunLoop.main.add(timer, forMode: .common)
        pollTimer = timer

        enforceNow()
    }

    func stop() {
        observation?.invalidate()
        observation = nil
        pollTimer?.invalidate()
        pollTimer = nil
        isRunning = false
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Chamado quando o app volta ao primeiro plano: o iOS pode ter desativado
    /// a sessão de áudio enquanto estávamos em segundo plano.
    func resume() {
        guard isRunning else { return }
        activateSession()
        enforceNow()
    }

    /// Aplica o teto uma vez, sem manter o monitoramento (usado na tela dos pais).
    func applyOnce(cap: Float) {
        self.cap = min(max(cap, 0), 1)
        activateSession()
        let current = session.outputVolume
        if current > self.cap {
            apply(self.cap)
        }
        systemVolume = min(current, self.cap)
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
    }

    /// Baixa o volume para o teto antes de abrir outro app, para que ele
    /// comece já limitado (o volume do sistema é global).
    func lowerToCap() {
        guard isRunning else { return }
        let current = session.outputVolume
        systemVolume = current
        guard current > cap else { return }
        apply(cap)
        systemVolume = cap
    }

    func enforceNow() {
        guard isRunning, !isApplying else { return }
        let current = session.outputVolume
        systemVolume = current
        guard current > cap + 0.005 else { return }
        apply(cap)
        systemVolume = cap
        corrections += 1
    }

    // MARK: - Integração com MPVolumeView

    /// Precisa ser chamado com um `MPVolumeView` já dentro da hierarquia de views.
    func attach(_ volumeView: MPVolumeView) {
        self.volumeView = volumeView
        _ = resolveSlider()
        if isRunning {
            // Fora do ciclo de update da view para não publicar estado no meio da renderização.
            DispatchQueue.main.async { [weak self] in
                self?.enforceNow()
            }
        }
    }

    /// O `MPVolumeView` só cria o slider interno depois do layout, então a
    /// busca é preguiçosa: feita de novo a cada tentativa até encontrar.
    private func resolveSlider() -> UISlider? {
        if let slider { return slider }
        guard let volumeView, let found = Self.findSlider(in: volumeView) else { return nil }
        slider = found
        return found
    }

    private static func findSlider(in view: UIView) -> UISlider? {
        if let slider = view as? UISlider { return slider }
        for subview in view.subviews {
            if let found = findSlider(in: subview) { return found }
        }
        return nil
    }

    // MARK: - Interno

    private func handleExternalChange(_ value: Float) {
        systemVolume = value
        guard isRunning, !isApplying, value > cap + 0.005 else { return }
        apply(cap)
        systemVolume = cap
        corrections += 1
    }

    private func apply(_ value: Float) {
        guard let slider = resolveSlider() else { return }
        isApplying = true
        slider.value = min(max(value, 0), 1)
        slider.sendActions(for: .touchUpInside)
        isApplying = false
    }

    private func activateSession() {
        // .mixWithOthers evita interromper música/vídeo que já esteja tocando.
        try? session.setCategory(.playback, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
    }
}
