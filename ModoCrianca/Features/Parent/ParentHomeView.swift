import SwiftUI

/// Painel dos pais. Tudo aqui exige ter passado pela senha.
struct ParentHomeView: View {
    @EnvironmentObject private var store: SettingsStore
    @EnvironmentObject private var usage: UsageTracker

    var startKidMode: () -> Void

    @State private var showPINChange = false

    var body: some View {
        NavigationStack {
            List {
                startSection
                appsSection
                volumeSection
                timeSection
                securitySection
                helpSection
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
        }
    }

    // MARK: - Seções

    private var startSection: some View {
        Section {
            Button(action: startKidMode) {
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
        }
    }

    private var helpSection: some View {
        Section("Bloqueio de verdade") {
            NavigationLink {
                SetupGuideView()
            } label: {
                Label("Como travar o iPad na tela da criança", systemImage: "lock.shield.fill")
            }
        }
    }

    private var limitationsFooter: some View {
        Section {
            EmptyView()
        } footer: {
            Text("""
            Este app controla o que aparece na tela e o volume enquanto está aberto. \
            O bloqueio de outros apps e da saída para a Tela Inicial é feito pelo \
            Acesso Guiado do iOS — veja o guia acima.
            """)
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
