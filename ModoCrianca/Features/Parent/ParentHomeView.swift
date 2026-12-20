import SwiftUI

/// Painel dos pais. Tudo aqui exige ter passado pela senha.
struct ParentHomeView: View {
    @EnvironmentObject private var store: SettingsStore
    @EnvironmentObject private var usage: UsageTracker
    @EnvironmentObject private var guidedAccess: GuidedAccessController

    var startKidMode: () -> Void

    @State private var showPINChange = false
    @State private var showGuidedAccessWarning = false
    @State private var showAutoLockHint = false

    var body: some View {
        NavigationStack {
            List {
                startSection
                guidedAccessSection
                appsSection
                volumeSection
                timeSection
                securitySection
                limitationsFooter
            }
            .navigationTitle("Modo Criança")
            .sheet(isPresented: $showPINChange) {
                NavigationStack {
                    PINSetupView(title: "Nova senha parental") {
                        showPINChange = false
                    }
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Cancelar") { showPINChange = false }
                        }
                    }
                }
            }
            .confirmationDialog(
                "Acesso Guiado desligado",
                isPresented: $showGuidedAccessWarning,
                titleVisibility: .visible
            ) {
                Button("Iniciar mesmo assim") { startKidMode() }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Sem o Acesso Guiado, a criança sai do app pelo botão Início. Ative em Ajustes › Acessibilidade › Acesso Guiado.")
            }
            .alert("Trave o iPad com 3 cliques", isPresented: $showAutoLockHint) {
                Button("Entendi") {}
            } message: {
                Text("O iPad não autorizou o bloqueio automático — esse recurso só existe em aparelho gerenciado por escola/empresa.\n\nCom o app aberto, dê três cliques no botão Início, toque em Opções, desative “Botões de Volume” e toque em Iniciar.")
            }
            .onAppear {
                guidedAccess.refresh()
            }
        }
    }

    // MARK: - Seções

    private var startSection: some View {
        Section {
            Button(action: startKidModeTapped) {
                HStack(spacing: 14) {
                    Image(systemName: "figure.and.child.holdinghands")
                        .font(.title2)
                        .frame(width: 34)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Iniciar modo criança")
                            .font(.headline)
                        Text("Tranca a tela nos apps liberados")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                .padding(.vertical, 6)
                .contentShape(Rectangle())
            }
            .tint(Theme.accent)
        } footer: {
            Text("A senha parental é necessária para sair do modo criança.")
        }
    }

    private var guidedAccessSection: some View {
        Section {
            NavigationLink {
                SetupGuideView()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: guidedAccess.isEnabled ? "lock.shield.fill" : "exclamationmark.triangle.fill")
                        .font(.title3)
                        .foregroundStyle(guidedAccess.isEnabled ? Theme.success : .orange)
                        .frame(width: 30)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(guidedAccess.isEnabled ? "Acesso Guiado ligado" : "Acesso Guiado desligado")
                            .font(.subheadline.weight(.semibold))
                        Text(guidedAccess.isEnabled
                             ? "Toque em Iniciar e depois dê 3 cliques no botão Início."
                             : "Sem ele, a criança sai pelo botão Início.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 4)
            }
        } footer: {
            if !guidedAccess.isEnabled {
                Text("Ative em Ajustes › Acessibilidade › Acesso Guiado e defina um código.")
            }
        }
    }

    private var appsSection: some View {
        Section("Apps permitidos") {
            NavigationLink {
                AllowedAppsEditorView()
            } label: {
                LabeledContent {
                    Text("\(store.settings.allowedApps.count)")
                } label: {
                    Label("Apps liberados", systemImage: "square.grid.2x2.fill")
                }
            }
        }
    }

    private var volumeSection: some View {
        Section("Volume") {
            NavigationLink {
                VolumeSettingsView()
            } label: {
                LabeledContent {
                    Text("\(Int((store.settings.volumeCap * 100).rounded()))%")
                } label: {
                    Label("Volume máximo", systemImage: "speaker.wave.2.fill")
                }
            }
        }
    }

    private var timeSection: some View {
        Section("Tempo de uso") {
            Picker("Limite diário", selection: limitBinding) {
                Text("Sem limite").tag(0)
                ForEach([15, 30, 45, 60, 90, 120, 180], id: \.self) { minutes in
                    Text("\(minutes) min").tag(minutes)
                }
            }

            LabeledContent("Usado hoje") {
                Text(formatDuration(usage.usedSeconds))
                    .monospacedDigit()
            }

            Button("Zerar contagem de hoje") {
                usage.resetToday()
                Haptics.success()
            }
        }
    }

    private var securitySection: some View {
        Section("Segurança") {
            Toggle("Pedir senha ao voltar ao app", isOn: lockOnBackgroundBinding)
            Toggle("Usar Face ID / Touch ID", isOn: biometricsBinding)

            Button("Trocar senha parental") {
                showPINChange = true
            }

            if guidedAccess.autoUnsupported {
                Button("Tentar bloqueio automático de novo") {
                    guidedAccess.resetAutoDetection()
                    Haptics.tap()
                }
            }
        }
    }

    private var limitationsFooter: some View {
        Section {
            EmptyView()
        } footer: {
            Text("""
            Este app controla o que aparece na tela e o volume enquanto está aberto. \
            O bloqueio do botão Início e dos outros apps é feito pelo Acesso Guiado \
            e pelo Tempo de Uso — veja o guia acima.
            """)
        }
    }

    // MARK: - Ações

    private func startKidModeTapped() {
        guard guidedAccess.isEnabled else {
            showGuidedAccessWarning = true
            return
        }

        if guidedAccess.autoUnsupported {
            startKidMode()
            return
        }

        // Em iPad supervisionado o sistema prende o app sozinho; em iPad
        // pessoal isto retorna false e mostramos as instruções dos 3 cliques.
        guidedAccess.requestStart { success in
            startKidMode()
            if !success {
                showAutoLockHint = true
            }
        }
    }

    // MARK: - Bindings

    private var limitBinding: Binding<Int> {
        Binding(
            get: { store.settings.dailyLimitMinutes },
            set: { value in store.update { $0.dailyLimitMinutes = value } }
        )
    }

    private var lockOnBackgroundBinding: Binding<Bool> {
        Binding(
            get: { store.settings.lockOnBackground },
            set: { value in store.update { $0.lockOnBackground = value } }
        )
    }

    private var biometricsBinding: Binding<Bool> {
        Binding(
            get: { store.settings.biometricsEnabled },
            set: { value in store.update { $0.biometricsEnabled = value } }
        )
    }
}
