import SwiftUI

/// Guia para transformar o app em um bloqueio real usando recursos do sistema.
struct SetupGuideView: View {
    var body: some View {
        List {
            Section {
                Text("Um app comum do iPadOS não pode impedir a saída para a Tela Inicial. Para travar o iPad de verdade, use o Acesso Guiado junto com este app.")
                    .font(.callout)
            }

            Section("Acesso Guiado (recomendado)") {
                step(1, "Ajustes › Acessibilidade › Acesso Guiado")
                step(2, "Ative o Acesso Guiado e defina um código diferente da senha parental")
                step(3, "Abra o Modo Criança e toque em “Iniciar modo criança”")
                step(4, "Saia do app e volte a ele com três cliques no botão lateral (ou botão de Início)")
                step(5, "Toque em “Opções” e desative “Sair do Acesso Guiado” se quiser impedir a saída")
                step(6, "Toque em “Iniciar” — agora a criança fica presa nesta tela")
            }

            Section {
                Text("Para sair: três cliques no botão lateral, digite o código do Acesso Guiado e toque em “Encerrar”.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Alternativa: Tempo de Uso") {
                Text("Ajustes › Tempo de Uso › Limites de Apps permite bloquear apps e categorias com uma senha. É o único jeito de impedir a abertura de apps fora deste app sem supervisão.")
                    .font(.callout)
                Text("Combine os dois: Tempo de Uso bloqueia o resto do sistema, este app entrega a experiência da criança.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Por que o volume não pode ser travado de vez") {
                Text("O iOS não oferece API para bloquear o volume do sistema. Este app reaplica o teto a cada meio segundo enquanto está aberto, mas os botões físicos sempre conseguem subir o volume por um instante.")
                    .font(.callout)
            }

            Section("Uso em escola ou instituição") {
                Text("Para vários iPads, o caminho é MDM com “Modo App Único” (Single App Mode). Nesse modo o aparelho só executa este app, sem botões, sem Tela Inicial e sem como sair.")
                    .font(.callout)
            }
        }
        .navigationTitle("Bloqueio real")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func step(_ number: Int, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.footnote.bold())
                .frame(width: 22, height: 22)
                .background(Circle().fill(Theme.accent.opacity(0.15)))
                .foregroundStyle(Theme.accent)
            Text(text)
                .font(.callout)
        }
        .padding(.vertical, 2)
    }
}
