import SwiftUI

/// Portão de entrada dos pais: senha + Face ID/Touch ID + bloqueio progressivo.
struct ParentGateView: View {
    @EnvironmentObject private var auth: ParentalAuth
    @EnvironmentObject private var store: SettingsStore

    var title: String = "Área dos pais"
    var subtitle: String = "Digite a senha parental para continuar."
    var onSuccess: () -> Void

    @State private var errorText: String?
    @State private var canUseBiometrics = false

    var body: some View {
        ZStack {
            Theme.parentGradient.ignoresSafeArea()

            if auth.isLockedOut {
                lockedView
            } else {
                PINPad(
                    title: title,
                    subtitle: subtitle,
                    errorText: errorText,
                    showsBiometrics: canUseBiometrics && store.settings.biometricsEnabled,
                    onBiometrics: { Task { await runBiometrics() } },
                    onSubmit: submit
                )
            }
        }
        .task {
            canUseBiometrics = auth.hasPIN && auth.canUseBiometrics()
            if canUseBiometrics && store.settings.biometricsEnabled {
                await runBiometrics()
            }
        }
    }

    private var lockedView: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            VStack(spacing: 14) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 48))
                    .foregroundStyle(Theme.danger)
                Text("Muitas tentativas")
                    .font(.title2.bold())
                Text("Por segurança, aguarde \(auth.lockoutRemaining) segundo(s).")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(32)
        }
    }

    private func submit(_ pin: String) {
        if auth.verify(pin) {
            errorText = nil
            Haptics.success()
            onSuccess()
        } else {
            Haptics.error()
            if auth.isLockedOut {
                errorText = "Bloqueado por \(auth.lockoutRemaining) segundo(s)."
            } else {
                let remaining = ParentalAuth.attemptsPerLockout - (auth.failedAttempts % ParentalAuth.attemptsPerLockout)
                errorText = "Senha incorreta. \(remaining) tentativa(s) antes do bloqueio."
            }
        }
    }

    @MainActor
    private func runBiometrics() async {
        guard store.settings.biometricsEnabled else { return }
        if await auth.verifyWithBiometrics() {
            errorText = nil
            Haptics.success()
            onSuccess()
        }
    }
}
