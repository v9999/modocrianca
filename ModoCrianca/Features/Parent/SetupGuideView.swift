import SwiftUI

/// Guia para transformar o app em um bloqueio real usando recursos do sistema.
struct SetupGuideView: View {
    var body: some View {
        List {
            Section {
                Text("Um app comum do iPadOS não pode bloquear o botão Início. Quem faz isso é o Acesso Guiado, um recurso do próprio iPad.")
                    .font(.callout)
            }

            Section("Acesso Guiado — configurar uma vez") {
                step(1, "Ajustes › Acessibilidade › Acesso Guiado → ative")
                step(2, "Toque em “Código do Acesso Guiado” e defina um código diferente da senha parental")
                step(3, "Abra o Modo Criança, entre como adulto e toque em “Iniciar modo criança”")
                step(4, "Com a tela da criança aberta, dê três cliques no botão Início (iPads sem botão Início: três cliques no botão lateral ou no topo)")
                step(5, "Toque em “Opções” e desative “Botões de Volume” — a criança deixa de subir o volume pelos botões físicos")
                step(6, "Toque em “Iniciar”. A partir daí o botão Início, o gesto da Tela Inicial e o app switcher ficam bloqueados")
            }

            Section {
                Text("Para sair: três cliques no botão Início, digite o código do Acesso Guiado e toque em “Encerrar”.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text("Se o toque triplo não abrir o Acesso Guiado, confira Ajustes › Acessibilidade › Atalho de Acessibilidade e marque “Acesso Guiado”.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text("O app tenta ligar o Acesso Guiado sozinho ao iniciar o modo criança, mas o iPadOS só permite isso em aparelho supervisionado (escola/empresa). Em iPad pessoal, os três cliques são obrigatórios.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Alternativa: Tempo de Uso") {
                Text("Ajustes › Tempo de Uso › Limites de Apps permite bloquear apps e categorias com uma senha. É o único jeito de impedir a abertura de apps fora deste app sem supervisão.")
                    .font(.callout)
                Text("Combine os dois: o Tempo de Uso bloqueia o resto do sistema e este app entrega a experiência da criança.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Por que o volume não pode ser travado de vez") {
                Text("O iOS não oferece API para bloquear o volume do sistema. Este app reaplica o teto a cada meio segundo enquanto está aberto.")
                    .font(.callout)
                Text("Com o Acesso Guiado ativo, desative “Botões de Volume” nas opções: aí os botões físicos param de funcionar e o teto do app vale de verdade.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Por que nem todos os apps aparecem na lista") {
                Text("O iPadOS não permite que um app leia a lista de apps instalados. Este app abre outros apps pelo endereço (URL scheme) que cada um publica — quem não publica um endereço não pode ser aberto por aqui.")
                    .font(.callout)
                Text("Na lista de apps liberados há mais de 100 apps conhecidos, com busca. Se o seu não estiver lá, toque em “Adicionar app personalizado” e escolha “Atalho”: você cria um atalho “Abrir App” no app Atalhos do iPad e o Modo Criança passa a abrir qualquer app por ele.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                Text("A lista completa (com todos os apps instalados) só é possível com o framework Family Controls, que exige um entitlement aprovado pela Apple e conta paga de desenvolvedor.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }

            Section("Uso em escola ou instituição") {
                Text("Para vários iPads, o caminho é MDM com “Modo App Único” (Single App Mode). Nesse modo o aparelho só executa este app, sem botões, sem Tela Inicial e sem como sair — e o bloqueio automático do app passa a funcionar.")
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
