import SwiftUI
import UIKit

/// Máquina de estados principal.
///
/// `.gate`    → tela de senha (estado inicial sempre que o app abre)
/// `.parent`  → painel dos pais
/// `.kid`     → tela da criança
struct RootView: View {
    @EnvironmentObject private var store: SettingsStore
    @EnvironmentObject private var auth: ParentalAuth
    @EnvironmentObject private var volume: VolumeCapController
    @EnvironmentObject private var usage: UsageTracker
    @Environment(\.scenePhase) private var scenePhase

    private enum Phase {
        case gate
        case parent
        case kid
    }

    @State private var phase: Phase = .gate
    @State private var needsPINSetup = false
    @State private var showExitGate = false
    @State private var kidLocked = false
    @State private var launchedExternalApp = false
    @State private var wentToBackground = false

    var body: some View {
        ZStack {
            switch phase {
            case .gate:
                if needsPINSetup {
                    PINSetupView {
                        needsPINSetup = false
                        phase = .parent
                    }
                } else {
                    ParentGateView {
                        phase = .parent
                    }
                }

            case .parent:
                ParentHomeView(startKidMode: startKidMode)

            case .kid:
                KidHomeView(
                    onRequestExit: { showExitGate = true },
                    onWillOpenApp: { launchedExternalApp = true }
                )
                .overlay {
                    if kidLocked {
                        lockOverlay
                    }
                }
            }
        }
        .onAppear {
            needsPINSetup = !auth.hasPIN
        }
        .sheet(isPresented: $showExitGate) {
            ParentGateView(
                title: "Sair do modo criança",
                subtitle: "Um adulto precisa confirmar a senha."
            ) {
                exitKidMode()
            }
        }
        .onChange(of: scenePhase) { newPhase in
            handleScenePhase(newPhase)
        }
    }

    // MARK: - Overlay de rebloqueio

    private var lockOverlay: some View {
        ParentGateView(
            title: "Bloqueado",
            subtitle: "Um adulto precisa desbloquear para continuar."
        ) {
            kidLocked = false
        }
    }

    // MARK: - Transições

    private func startKidMode() {
        volume.start(cap: store.settings.volumeCap)
        usage.configure(limitMinutes: store.settings.dailyLimitMinutes)
        usage.start()
        UIApplication.shared.isIdleTimerDisabled = true
        kidLocked = false
        launchedExternalApp = false
        wentToBackground = false
        withAnimation(.easeInOut(duration: 0.25)) {
            phase = .kid
        }
    }

    private func exitKidMode() {
        usage.stop()
        volume.stop()
        UIApplication.shared.isIdleTimerDisabled = false
        kidLocked = false
        showExitGate = false
        withAnimation(.easeInOut(duration: 0.25)) {
            phase = .parent
        }
    }

    private func handleScenePhase(_ newPhase: ScenePhase) {
        guard phase == .kid else { return }

        switch newPhase {
        case .background:
            wentToBackground = true

        case .active:
            volume.resume()
            usage.start()

            if launchedExternalApp {
                // A criança voltou de um app liberado: não trava nada.
                launchedExternalApp = false
                wentToBackground = false
            } else if wentToBackground {
                if store.settings.lockOnBackground {
                    kidLocked = true
                }
                wentToBackground = false
            }

        default:
            break
        }
    }
}
