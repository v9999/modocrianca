import SwiftUI

/// Escolha dos apps que aparecem na tela da criança.
struct AllowedAppsEditorView: View {
    @EnvironmentObject private var store: SettingsStore

    @State private var showCustomSheet = false
    @State private var query = ""
    @State private var failedTest: AllowedApp?

    var body: some View {
        List {
            allowedSection
            suggestionsSections
            customSection
        }
        .navigationTitle("Apps permitidos")
        .searchable(
            text: $query,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: "Buscar app ou endereço"
        )
        .toolbar { EditButton() }
        .sheet(isPresented: $showCustomSheet) {
            CustomAppSheet { app in
                add(app)
            }
        }
        .alert(
            "O app não respondeu",
            isPresented: Binding(
                get: { failedTest != nil },
                set: { if !$0 { failedTest = nil } }
            ),
            presenting: failedTest
        ) { _ in
            Button("OK", role: .cancel) {}
        } message: { app in
            Text("Nada respondeu ao endereço “\(app.urlScheme)”.\n\nVerifique se o app está instalado neste iPad ou se o endereço está correto.")
        }
    }

    // MARK: - Liberados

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
                            .lineLimit(1)
                            .truncationMode(.middle)
                    }
                }
                .contextMenu {
                    Button {
                        test(app)
                    } label: {
                        Label("Testar abertura", systemImage: "arrow.up.forward.app")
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
            Text("Use “Editar” para reordenar ou remover. Deslize para a esquerda para excluir. Pressione e segure para testar se o app abre.")
        }
    }

    // MARK: - Sugeridos

    @ViewBuilder
    private var suggestionsSections: some View {
        if grouped.isEmpty {
            Section {
                Text(query.trimmingCharacters(in: .whitespaces).isEmpty
                     ? "Todos os apps do catálogo já foram liberados."
                     : "Nenhum app encontrado para “\(query)”.")
                    .foregroundStyle(.secondary)
            }
        } else {
            ForEach(grouped) { section in
                Section {
                    ForEach(section.entries) { entry in
                        suggestionRow(entry.app)
                    }
                } header: {
                    Label(section.category.title, systemImage: section.category.symbolName)
                }
            }
        }
    }

    private func suggestionRow(_ app: AllowedApp) -> some View {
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
                        .lineLimit(1)
                        .truncationMode(.middle)
                }
                Spacer()
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(Theme.accent)
            }
        }
        .tint(.primary)
        .contextMenu {
            Button {
                test(app)
            } label: {
                Label("Testar abertura", systemImage: "arrow.up.forward.app")
            }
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
            Text("Não achou o app? Ele pode não publicar um endereço próprio. Nesse caso, use a opção “Atalho” para abri-lo pelo app Atalhos do iPad.")
        }
    }

    // MARK: - Dados

    private var grouped: [CatalogSection] {
        let taken = Set(store.settings.allowedApps.map(\.normalizedScheme))
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        let available = KnownApps.all.filter { entry in
            guard !taken.contains(entry.app.normalizedScheme) else { return false }
            guard !trimmed.isEmpty else { return true }
            return entry.app.name.localizedCaseInsensitiveContains(trimmed)
                || entry.app.urlScheme.localizedCaseInsensitiveContains(trimmed)
        }

        return AppCategory.allCases.compactMap { category in
            let entries = available.filter { $0.category == category }
            return entries.isEmpty ? nil : CatalogSection(category: category, entries: entries)
        }
    }

    private func add(_ app: AllowedApp) {
        store.update { settings in
            guard !settings.allowedApps.contains(where: { $0.normalizedScheme == app.normalizedScheme }) else { return }
            settings.allowedApps.append(app)
        }
    }

    private func test(_ app: AllowedApp) {
        Task { @MainActor in
            let success = await AppLauncher.open(app)
            if success {
                Haptics.success()
            } else {
                Haptics.error()
                failedTest = app
            }
        }
    }
}

/// Seção do catálogo já agrupada por categoria.
private struct CatalogSection: Identifiable {
    let category: AppCategory
    let entries: [CatalogEntry]

    var id: AppCategory { category }
}

/// Formulário para um app que não está no catálogo.
private struct CustomAppSheet: View {
    @Environment(\.dismiss) private var dismiss

    var onAdd: (AllowedApp) -> Void

    private enum Mode: String, CaseIterable, Identifiable {
        case direct = "Endereço do app"
        case shortcut = "Atalho"

        var id: String { rawValue }
    }

    @State private var mode: Mode = .direct
    @State private var name = ""
    @State private var scheme = ""
    @State private var shortcutName = ""

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var resolvedScheme: String? {
        switch mode {
        case .direct:
            let value = scheme.trimmingCharacters(in: .whitespacesAndNewlines)
            return value.isEmpty ? nil : value
        case .shortcut:
            let value = shortcutName.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !value.isEmpty else { return nil }
            var components = URLComponents()
            components.scheme = "shortcuts"
            components.host = "run-shortcut"
            components.queryItems = [URLQueryItem(name: "name", value: value)]
            return components.url?.absoluteString
        }
    }

    private var canSave: Bool {
        !trimmedName.isEmpty && resolvedScheme != nil
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Como abrir") {
                    Picker("Modo", selection: $mode) {
                        ForEach(Mode.allCases) { option in
                            Text(option.rawValue).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("App") {
                    TextField("Nome (ex.: Meu jogo)", text: $name)
                        .textInputAutocapitalization(.words)

                    if mode == .direct {
                        TextField("Endereço (ex.: meuapp ou meuapp://)", text: $scheme)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    } else {
                        TextField("Nome exato do atalho", text: $shortcutName)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                }

                Section {
                    if mode == .direct {
                        Text("O endereço é o “URL scheme” que o app publica. Se o app não tiver um, ele não responde a este endereço — use a opção Atalho.")
                    } else {
                        Text("Funciona com qualquer app, mesmo os que não têm endereço próprio:\n\n1. Abra o app Atalhos no iPad e toque em +.\n2. Adicione a ação “Abrir App” e escolha o app.\n3. Dê ao atalho o nome que você digitou aqui.\n\nO atalho precisa existir neste iPad.")
                    }
                }
                .font(.footnote)
                .foregroundStyle(.secondary)
            }
            .navigationTitle("App personalizado")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Adicionar") {
                        guard let resolvedScheme else { return }
                        onAdd(
                            AllowedApp(
                                name: trimmedName,
                                urlScheme: resolvedScheme,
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
