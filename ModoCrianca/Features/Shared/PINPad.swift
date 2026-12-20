import SwiftUI

/// Teclado numérico + indicador de dígitos.
///
/// Envia automaticamente ao completar 6 dígitos e também aceita senhas de
/// 4 ou 5 dígitos pelo botão "Continuar".
struct PINPad: View {
    var title: String
    var subtitle: String?
    var errorText: String?
    var length: Int = ParentalAuth.maxPINLength
    var showsBiometrics: Bool = false
    var onBiometrics: (() -> Void)?
    var onSubmit: (String) -> Void

    @State private var entered = ""
    @State private var shake: CGFloat = 0

    private let rows: [[String]] = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"]
    ]

    var body: some View {
        VStack(spacing: 22) {
            VStack(spacing: 6) {
                Text(title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }

            dots
                .modifier(ShakeEffect(animatableData: shake))

            Text(errorText ?? " ")
                .font(.footnote.weight(.medium))
                .foregroundStyle(errorText == nil ? .clear : Theme.danger)
                .multilineTextAlignment(.center)
                .frame(minHeight: 18)

            keypad

            HStack(spacing: 12) {
                if showsBiometrics, let onBiometrics {
                    Button(action: onBiometrics) {
                        Image(systemName: "faceid")
                            .font(.title3)
                            .frame(width: 48, height: 48)
                    }
                    .buttonStyle(.bordered)
                    .clipShape(Circle())
                    .accessibilityLabel("Usar Face ID")
                }

                Button("Continuar") { submit() }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)
                    .disabled(entered.count < ParentalAuth.minPINLength)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 28)
        .frame(maxWidth: 420)
        .onChange(of: errorText) { _, newValue in
            guard newValue != nil else { return }
            entered = ""
            withAnimation(.linear(duration: 0.4)) { shake += 1 }
        }
    }

    private var dots: some View {
        HStack(spacing: 16) {
            ForEach(0..<length, id: \.self) { index in
                Circle()
                    .fill(index < entered.count ? Theme.accent : Color(.systemGray4))
                    .frame(width: 14, height: 14)
                    .scaleEffect(index < entered.count ? 1 : 0.75)
                    .animation(.spring(response: 0.2, dampingFraction: 0.6), value: entered.count)
            }
        }
        .accessibilityLabel("\(entered.count) de \(length) dígitos digitados")
    }

    private var keypad: some View {
        VStack(spacing: 14) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 18) {
                    ForEach(row, id: \.self) { key in
                        digitButton(key)
                    }
                }
            }
            HStack(spacing: 18) {
                Color.clear.frame(width: 76, height: 76)
                digitButton("0")
                Button {
                    guard !entered.isEmpty else { return }
                    entered.removeLast()
                    Haptics.tap()
                } label: {
                    Image(systemName: "delete.left")
                        .font(.title2)
                        .frame(width: 76, height: 76)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .accessibilityLabel("Apagar")
            }
        }
    }

    private func digitButton(_ digit: String) -> some View {
        Button {
            press(digit)
        } label: {
            Text(digit)
                .font(.system(size: 30, weight: .medium, design: .rounded))
                .frame(width: 76, height: 76)
                .background(Circle().fill(Color(.secondarySystemBackground)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(.primary)
        .accessibilityLabel("Dígito \(digit)")
    }

    private func press(_ digit: String) {
        guard entered.count < length else { return }
        Haptics.tap()
        entered.append(digit)
        if entered.count == length {
            submit()
        }
    }

    private func submit() {
        guard entered.count >= ParentalAuth.minPINLength else { return }
        let pin = entered
        entered = ""
        onSubmit(pin)
    }
}
