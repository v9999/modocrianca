import SwiftUI

/// Tela da criança: só os apps liberados, em botões grandes.
struct KidHomeView: View {
    @EnvironmentObject private var store: SettingsStore
    @EnvironmentObject private var usage: UsageTracker
    @EnvironmentObject private var volume: VolumeCapController

    var onRequestExit: () -> Void
    /// Avisa que estamos saindo para outro app, para não rebloquear ao voltar.
    var onWillOpenApp: () -> Void

    @State private var failedApp: AllowedApp?

    private let columns = [GridItem(.adaptive(minimum: 150, maximum: 260), spacing: 20)]

    var body: some View {
        ZStack {
            Theme.kidGradient.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                content
                footer
            }

            if usage.isExpired {
                timeUpOverlay
            }
        }
        .systemVolumeBridge(volume)
        .alert(
            "Não foi possível abrir",
            isPresented: Binding(
                get: { failedApp != nil },
                set: { if !$0 { failedApp = nil } }
            ),
            presenting: failedApp
        ) { _ in
            Button("OK", role: .cancel) {}
        } message: { app in
            Text("O app \(app.name) não respondeu ao endereço \(app.urlScheme)://.\n\nVerifique se ele está instalado ou peça a um adulto para corrigir o link nas configurações.")
        }
    }

    // MARK: - Partes

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Olá! 👋")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                Text(Date(), style: .time)
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if let remaining = usage.remainingSeconds {
                Label(formatDuration(remaining), systemImage: "hourglass")
                    .font(.headline.monospacedDigit())
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        Capsule().fill(remaining < 300 ? Theme.danger.opacity(0.15) : Color.white.opacity(0.7))
                    )
                    .foregroundStyle(remaining < 300 ? Theme.danger : Color.primary)
            }
        }
        .padding(.horizontal, 28)
        .padding(.top, 20)
    }

    @ViewBuilder
    private var content: some View {
        if store.settings.allowedApps.isEmpty {
            emptyState
        } else {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(store.settings.allowedApps) { app in
                        tile(app)
                    }
                }
                .padding(28)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 56))
                .foregroundStyle(.secondary)
            Text("Nenhum app liberado")
                .font(.title3.bold())
            Text("Peça a um adulto para escolher os apps no modo dos pais.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func tile(_ app: AllowedApp) -> some View {
        let tint = Color(hex: app.tintHex) ?? Theme.accent
        return Button {
            launch(app)
        } label: {
            VStack(spacing: 14) {
                Image(systemName: app.symbolName)
                    .font(.system(size: 46, weight: .semibold))
                    .frame(height: 58)
                Text(app.name)
                    .font(.headline)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(maxWidth: .infinity, minHeight: 148)
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                    .fill(tint.opacity(0.16))
            )
            .overlay(
                RoundedRectangle(cornerRadius: Theme.cardRadius, style: .continuous)
                    .strokeBorder(tint.opacity(0.35), lineWidth: 1.5)
            )
            .foregroundStyle(tint)
            .shadow(color: tint.opacity(0.12), radius: 10, y: 4)
        }
        .buttonStyle(PressableTileStyle())
        .accessibilityLabel("Abrir \(app.name)")
    }

    private var footer: some View {
        HStack {
            Spacer()
            Button(action: onRequestExit) {
                Label("Pais", systemImage: "lock.fill")
                    .font(.footnote.weight(.medium))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.white.opacity(0.55)))
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .opacity(0.7)
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 18)
    }

    private var timeUpOverlay: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()

            VStack(spacing: 18) {
                Image(systemName: "hourglass.bottomhalf.filled")
                    .font(.system(size: 56))
                    .foregroundStyle(Theme.danger)
                Text("Tempo esgotado")
                    .font(.largeTitle.bold())
                Text("O tempo de hoje acabou. Chame um adulto.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)

                Button("Chamar um adulto", action: onRequestExit)
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding(.top, 8)
            }
            .padding(36)
        }
        .transition(.opacity)
    }

    // MARK: - Ações

    private func launch(_ app: AllowedApp) {
        guard !usage.isExpired else { return }
        volume.lowerToCap()
        onWillOpenApp()
        Task { @MainActor in
            let success = await AppLauncher.open(app)
            if !success {
                Haptics.error()
                failedApp = app
            }
        }
    }
}
