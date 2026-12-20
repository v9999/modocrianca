import SwiftUI

/// Escolha dos apps que aparecem na tela da criança.
struct AllowedAppsEditorView: View {
    @EnvironmentObject private var store: SettingsStore

    @State private var showCustomSheet = false

    var body: some View {
        List {
            allowedSection
            suggestionsSection
            customSection
        }
        .navigationTitle("Apps permitidos")
        .toolbar { EditButton() }
        .sheet(isPresented: $showCustomSheet) {
            CustomAppSheet { app in
                add(app)
            }
        }
    }

    private var allowedSection: some View {
        Section {
            if store.settings.allowedApps.isEmpty {
                Text("Nenhum app liberado ainda.")
                    .foregroundStyle(.secondary)
            }

            ForEach(store.settings.allowedApps) { app in
                HStack(spacing: 12) {
                    Image(systemName: app.symbolName)
                        .frame(width: 28)
                        .foregroundStyle(Color(hex: app.tintHex) ?? Theme.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(app.name)
                        Text(app.urlScheme)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .onDelete { indexSet in
                store.update { $0.allowedApps.remove(atOffsets: indexSet) }
            }
            .onMove { source, destination in
                store.update { $0.allowedApps.move(fromOffsets: source, toOffset: destination) }
            }
        } header: {
            Text("Liberados (\(store.settings.allowedApps.count))")
        } footer: {
            Text("Use “Editar” para reordenar ou remover. Deslize para a esquerda para excluir.")
        }
    }

    private var suggestionsSection: some View {
        Section {
            ForEach(available) { app in
                Button {
                    add(app)
                    Haptics.tap()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: app.symbolName)
                            .frame(width: 28)
                            .foregroundStyle(Color(hex: app.tintHex) ?? Theme.accent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(app.name)
                            Text(app.urlScheme)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Theme.accent)
                    }
                }
                .tint(.primary)
            }
        } header: {
            Text("Sugeridos")
        } footer: {
            Text("Só aparecem aqui os apps que ainda não foram liberados.")
        }
    }

    private var customSection: some View {
        Section {
            Button {
                showCustomSheet = true
            } label: {
                Label("Adicionar app personalizado", systemImage: "plus")
            }
        } footer: {
            Text("Use o esquema de URL do app (ex.: “minecraft” ou “app://”). Apps que não expõem um esquema não podem ser abertos por aqui.")
        }
    }

    private var available: [AllowedApp] {
        let taken = Set(store.settings.allowedApps.map(\.normalizedScheme))
        return KnownApps.catalog.filter { !taken.contains($0.normalizedScheme) }
    }

    private func add(_ app: AllowedApp) {
        store.update { settings in
            guard !settings.allowedApps.contains(where: { $0.normalizedScheme == app.normalizedScheme }) else { return }
            settings.allowedApps.append(app)
        }
    }
}

/// Formulário para um app que não está no catálogo.
private struct CustomAppSheet: View {
    @Environment(\.dismiss) private var dismiss

    var onAdd: (AllowedApp) -> Void

    @State private var name = ""
    @State private var scheme = ""

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
            && !scheme.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("App") {
                    TextField("Nome (ex.: Meu jogo)", text: $name)
                        .textInputAutocapitalization(.words)
                    TextField("Esquema (ex.: meuapp)", text: $scheme)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }

                Section {
                    Text("Para descobrir o esquema de um app, procure por “<nome do app> URL scheme” na documentação do desenvolvedor. Se o app não tiver um, ele não pode ser aberto a partir daqui.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("App personalizado")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Adicionar") {
                        onAdd(
                            AllowedApp(
                                name: name.trimmingCharacters(in: .whitespaces),
                                urlScheme: scheme.trimmingCharacters(in: .whitespaces),
                                symbolName: "app.fill",
                                tintHex: "#5E5CE6"
                            )
                        )
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}
