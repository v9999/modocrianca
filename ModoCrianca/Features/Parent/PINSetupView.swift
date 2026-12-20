import SwiftUI

/// Criação / troca da senha parental (digita e confirma).
struct PINSetupView: View {
    @EnvironmentObject private var auth: ParentalAuth

    var title: String = "Crie a senha parental"
    var onComplete: () -> Void

    private enum Stage {
        case create
        case confirm
    }

    @State private var stage: Stage = .create
    @State private var firstPIN = ""
    @State private var errorText: String?

    var body: some View {
        ZStack {
            Theme.parentGradient.ignoresSafeArea()
            PINPad(
                title: stage == .create ? title : "Repita a senha",
                subtitle: stage == .create
                    ? "De 4 a 6 dígitos. Guarde longe da criança."
                    : "Digite novamente para confirmar.",
                errorText: errorText,
                onSubmit: handle
            )
        }
    }

    private func handle(_ pin: String) {
        switch stage {
        case .create:
            guard pin.count >= ParentalAuth.minPINLength else {
                errorText = "Use pelo menos 4 dígitos."
                return
            }
            firstPIN = pin
            errorText = nil
            stage = .confirm

        case .confirm:
            guard pin == firstPIN else {
                errorText = "As senhas não conferem. Comece de novo."
                firstPIN = ""
                stage = .create
                return
            }
            if auth.setPIN(pin) {
                errorText = nil
                Haptics.success()
                onComplete()
            } else {
                errorText = "Não foi possível salvar a senha."
            }
        }
    }
}
