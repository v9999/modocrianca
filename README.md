# Modo Criança — iPadOS 16+

App SwiftUI (iPad-only) que funciona como uma "tela infantil" com senha parental,
apps liberados, teto de volume e limite diário de uso.

```
ModoCrianca/
├── .github/workflows/
│   ├── ios.yml                      # build no simulador a cada push (sem segredos)
│   └── ios-release.yml              # IPA assinado + TestFlight (manual, opcional)
├── .gitignore
├── project.yml                      # projeto via XcodeGen
├── README.md
└── ModoCrianca/
    ├── Info.plist
    ├── Assets.xcassets/
    ├── App/
    │   ├── ModoCriancaApp.swift     # injeção de dependências
    │   └── RootView.swift           # máquina de estados (gate → pais → criança)
    ├── Core/
    │   ├── Models.swift             # AllowedApp, ParentalSettings
    │   ├── SettingsStore.swift      # persistência (UserDefaults + JSON)
    │   ├── KeychainStore.swift      # Keychain (ThisDeviceOnly)
    │   ├── PINHasher.swift          # PBKDF2-HMAC-SHA256
    │   ├── ParentalAuth.swift       # senha, biometria, bloqueio progressivo
    │   ├── UsageTracker.swift       # tempo de uso por dia (relógio de parede)
    │   ├── AppLauncher.swift        # abrir app por URL scheme
    │   └── KnownApps.swift          # catálogo de esquemas conhecidos
    ├── Volume/
    │   ├── VolumeCapController.swift
    │   └── SystemVolumeView.swift   # MPVolumeView invisível
    ├── Features/
    │   ├── Kid/KidHomeView.swift
    │   ├── Parent/ParentGateView.swift
    │   ├── Parent/ParentHomeView.swift
    │   ├── Parent/PINSetupView.swift
    │   ├── Parent/AllowedAppsEditorView.swift
    │   ├── Parent/VolumeSettingsView.swift
    │   ├── Parent/SetupGuideView.swift
    │   └── Shared/PINPad.swift
    └── Support/
        ├── Theme.swift
        └── Feedback.swift           # haptics, shake, estilo dos tiles
```

---

## O que este app faz (e o que ele **não** consegue fazer)

Um app de terceiros no iPadOS roda em sandbox: ele não pode encerrar, esconder ou
bloquear outros apps, nem travar o volume do sistema. Isso não é limitação do
código — é a política da Apple. Quem bloqueia de verdade é o **Acesso Guiado**,
o **Tempo de Uso** ou um **MDM**.

| Recurso | Status | Como |
|---|---|---|
| Senha parental | ✅ completo | PBKDF2 + Keychain + Face ID/Touch ID |
| Só mostrar apps escolhidos | ✅ completo | launcher de tiles na tela da criança |
| Abrir esses apps | ✅ funciona | `UIApplication.open` via URL scheme |
| Limitar volume | ⚠️ parcial | `MPVolumeView` + KVO, com o app aberto |
| Limite diário de tempo | ✅ completo | relógio de parede + persistência por dia |
| Impedir sair para a Tela Inicial | ❌ impossível no app | **Acesso Guiado** (obrigatório) |
| Impedir abrir outros apps fora do app | ❌ impossível no app | **Tempo de Uso** ou MDM |
| Bloquear apps pelo sistema (shield) | ❌ sem entitlement | `FamilyControls` exige aprovação da Apple |

Resumo prático: este app entrega a **experiência** da criança. O **cárcere** vem
do Acesso Guiado (um iPad) ou do Modo App Único via MDM (escolas).

---

## Como compilar

Requisitos: macOS com **Xcode 15+**, iPad com **iPadOS 16+** (testado em 16.6), conta Apple
(gratuita serve para testar no aparelho por 7 dias; paga para distribuir).

### Opção A — XcodeGen (recomendado)

```bash
brew install xcodegen
cd ModoCrianca
xcodegen generate
open ModoCrianca.xcodeproj
```

Depois, no Xcode: selecione o target `ModoCrianca` › *Signing & Capabilities* ›
escolha seu Team e troque o Bundle Identifier (`com.exemplo.modocrianca`).

### Opção B — projeto manual

1. Xcode › *File › New › Project › App*.
2. Nome `ModoCrianca`, Interface **SwiftUI**, Language **Swift**.
3. Em *Deployment Info*: **iPad only**, iOS **16.0**.
4. Apague o `ContentView.swift` e o `...App.swift` gerados.
5. Arraste a pasta `ModoCrianca/` (a interna) para o navegador do projeto,
   marcando *Create groups* e o target do app.
6. Em *Build Settings*:
   - `Info.plist File` → `ModoCrianca/Info.plist`
   - `Generate Info.plist File` → **No**
7. Confira no `Info.plist` as chaves `NSFaceIDUsageDescription` e
   `LSApplicationQueriesSchemes` (já estão no arquivo).

Não é necessário nenhum entitlement especial. O projeto usa **Swift 5 language
mode** (o padrão do template) — em Swift 6 estrito apareceriam avisos de
concorrência nos callbacks de KVO, que são inofensivos.

---

## GitHub Actions: compilar na nuvem

O repositório já vem com dois workflows. O principal (`ios.yml`) **não precisa
de conta paga da Apple, certificado nem segredo nenhum**.

| Workflow | Quando roda | O que faz | Precisa de |
|---|---|---|---|
| `iOS` (`ios.yml`) | push na `main`, PR, manual | gera o projeto com XcodeGen e compila para o **Simulador de iPad** sem assinatura; publica o `.app` como artefato por 14 dias | nada |
| `iOS IPA (sem assinatura)` (`ios-unsigned-ipa.yml`) | só manual | compila para iPad real (arm64) e empacota um `.ipa` **sem assinar** | nada |
| `iOS Release` (`ios-release.yml`) | só manual | gera um **IPA assinado** e, se marcado, envia para o **TestFlight** | conta paga + 4 secrets |

Os três rodam em `runs-on: macos-15` (Xcode 16.x). Se o GitHub aposentar essa
imagem, troque por outra `macos-XX` disponível (o projeto compila em Xcode 15+).

### Publicar e ver rodar

```bash
cd ModoCrianca
git init -b main
git add .
git commit -m "Modo Criança: app iPadOS 16+"
gh repo create modo-crianca --private --source=. --push
# sem gh: crie o repo no github.com e depois
# git remote add origin https://github.com/SEU_USUARIO/modo-crianca.git
# git push -u origin main
```

No GitHub: aba **Actions** › workflow **iOS** › run mais recente. O `.app` do
simulador fica em **Artifacts › ModoCrianca-simulator**.

**O que o CI pega:** qualquer erro de compilação Swift (é o "compilador de
verdade" que faltou neste ambiente Windows).
**O que o CI não faz:** instalar no iPad físico (build de simulador não é
assinado), testar comportamento real (Acesso Guiado, volume, URL schemes) nem
rodar testes — o projeto ainda não tem alvo de testes.

### Custo e limites

- Repositório **público**: minutos de macOS são gratuitos.
- Repositório **privado**: o runner macOS consome **10×** os minutos do plano
  gratuito (2.000 min/mês → ~200 min de macOS). Um build leva ~2–4 min, então
  o plano gratuito cobre dezenas de builds por mês.
- O `.xcodeproj` está no `.gitignore` porque é gerado pelo XcodeGen. Se preferir
  versioná-lo, remova `*.xcodeproj` e rode `xcodegen generate` uma vez.

### IPA sem assinatura (grátis) — instalar no iPad pelo Windows

O workflow **iOS IPA (sem assinatura)** compila para iPad real (arm64) e empacota
o `.ipa` **sem assinar** — nenhuma conta paga é necessária. A assinatura acontece
depois, no seu PC, com a sua conta Apple (a gratuita serve):

1. **Actions › iOS IPA (sem assinatura) › Run workflow**.
2. Baixe o artefato **`ModoCrianca-unsigned-ipa`** (contém `ModoCrianca-unsigned.ipa`).
3. No Windows, instale o **Sideloadly** (sideloadly.io) e o **iTunes** (para os
   drivers do iPad).
4. Conecte o iPad por cabo, arraste o `.ipa` para o Sideloadly, informe seu Apple
   ID — use uma **senha de app** gerada em appleid.apple.com, não a senha normal —
   e clique em **Start**.
5. No iPad, confie no app: **Ajustes › Geral › VPN e Gerenciamento de
   Dispositivo** › seu Apple ID › **Confiar**.

Limites da conta gratuita: o app **expira em 7 dias** (precisa reassinar), no
máximo 3 apps por vez, e não dá acesso a TestFlight/App Store. Se o Sideloadly
reclamar de bundle id, troque `PRODUCT_BUNDLE_IDENTIFIER` em `project.yml` por
algo único e rode o workflow de novo.

### IPA assinado (conta paga) — TestFlight

1. Troque o bundle id em `project.yml` (`PRODUCT_BUNDLE_IDENTIFIER`) por um
   único e seu (ex.: `br.com.seunome.modocrianca`).
2. Crie o app no **App Store Connect › My Apps › + › New App** com o mesmo
   bundle id (plataforma iOS). Sem esse registro o upload do TestFlight falha.
3. No App Store Connect › *Users and Access › Integrations › App Store Connect
   API*, crie uma chave com papel **Admin** (ou App Manager) e baixe o `.p8`
   (só pode baixar uma vez).
4. Em GitHub › *Settings › Secrets and variables › Actions*, crie:

   | Secret | Valor |
   |---|---|
   | `APPLE_TEAM_ID` | Team ID (10 caracteres) |
   | `ASC_KEY_ID` | ID da chave (na linha da chave criada) |
   | `ASC_ISSUER_ID` | Issuer ID (topo da página de Integrations) |
   | `ASC_PRIVATE_KEY` | conteúdo inteiro do `AuthKey_XXXX.p8`, incluindo `BEGIN`/`END` |

5. Rode **Actions › iOS Release › Run workflow**. O `.ipa` sai em
   **Artifacts › ModoCrianca-ipa**; marcando *upload_testflight*, o build vai
   direto para o TestFlight (leva alguns minutos para processar).
6. No iPad, instale o app **TestFlight** e aceite o convite em
   *App Store Connect › TestFlight › Internal Testing* (testadores internos não
   passam por revisão; builds expiram em 90 dias).

O número de build é automático (`github.run_number`), então cada execução gera um
build novo — o TestFlight recusa build repetido. A pergunta de exportação de
criptografia já está respondida no `Info.plist`
(`ITSAppUsesNonExemptEncryption = false`).

Sem os secrets, o workflow termina em verde com aviso e não gera nada — não
quebra o CI. Esse fluxo **não foi executado neste ambiente** (sem Mac); se o
primeiro archive falhar, o log costuma apontar bundle id, Team ou chave da API.

### Alternativas ao GitHub Actions

- **Xcode Cloud** (Apple): grátis 25 h/mês para membros pagos do Developer
  Program, integrado ao App Store Connect/TestFlight, interface sem YAML.
- **Codemagic / Bitrise**: geram IPA assinado com assistente visual.
- **Mac alugado** (MacinCloud, Scaleway Mac mini): necessário se quiser **rodar
  no iPad físico** ou usar o Simulador com interface — Actions só compila.

---

## Primeiro uso

1. Abre no **cadastro da senha** (4 a 6 dígitos, digitada duas vezes).
2. Cai no **painel dos pais**:
   - *Apps permitidos* → toque nos sugeridos para liberar.
   - *Volume* → ajuste o teto e use “Aplicar agora”.
   - *Tempo de uso* → limite diário.
   - *Segurança* → Face ID e rebloqueio ao voltar.
3. Toque em **Iniciar modo criança**.
4. A criança vê só os tiles liberados. O botão “Pais” (discreto, canto
   inferior) pede a senha para voltar.
5. Ao reabrir o app, ele **sempre** começa na tela de senha.

---

## Como cada parte funciona

### Senha parental
- `PINHasher.derive` usa **PBKDF2-HMAC-SHA256 com 200.000 iterações** e salt
  aleatório de 16 bytes (`SecRandomCopyBytes`).
- O blob `[versão|iterações|salt|hash]` fica no **Keychain** com
  `kSecAttrAccessibleWhenUnlockedThisDeviceOnly` — não entra em backup do
  iCloud e não migra para outro iPad.
- Comparação em **tempo constante**.
- 5 erros → bloqueio de 30 s, dobrando até 5 min. O bloqueio persiste em
  `UserDefaults`, então fechar o app não zera.
- Face ID/Touch ID via `LocalAuthentication` como atalho; a senha continua
  valendo sempre (inclusive quando a biometria falha).

> Um PIN de 6 dígitos tem 1 milhão de combinações. O que segura o ataque de força
> bruta é o custo por tentativa (~200k iterações) somado ao bloqueio progressivo.

### Apps permitidos
- O catálogo (`KnownApps`) tem apps populares com seus URL schemes.
- Os pais também podem digitar um esquema próprio.
- `UIApplication.open` não exige `LSApplicationQueriesSchemes`; só `canOpenURL`
  exige — por isso o app trata o callback de falha e mostra um alerta.
- **Não existe API pública para listar apps instalados.** Se o app não expõe
  URL scheme (ex.: Calculadora), ele não pode ser aberto por aqui.

### Volume
- `SystemVolumeView` coloca um `MPVolumeView` de 2×2 px na hierarquia e pega o
  `UISlider` interno.
- `VolumeCapController` observa `AVAudioSession.outputVolume` (KVO) **e** verifica
  a cada 0,5 s (o KVO não dispara de forma confiável enquanto o HUD de volume
  está na tela). Acima do teto, o slider é reposicionado.
- A sessão de áudio usa `.mixWithOthers` para não interromper música/vídeo.
- Antes de abrir um app liberado, o volume é baixado para o teto — como o volume
  do sistema é global, o outro app já começa limitado.
- **Limites:** o monitoramento só roda com o app em primeiro plano (quando outro
  app assume a tela, o iOS pausa este); os botões físicos sempre conseguem subir
  o volume por um instante antes da correção; fones com volume próprio (alguns
  Bluetooth) podem escapar.

### Tempo de uso
- `UsageTracker` usa **relógio de parede** (`Date`), não contagem de ticks: o
  timer do iOS é suspenso em segundo plano, o relógio não. Assim o tempo dentro
  de outros apps também conta.
- Persistido por dia (`usage.yyyy-MM-dd`); a virada de dia zera sozinha.
- Ao estourar, a tela da criança é coberta por “Tempo esgotado” e só um adulto
  consegue sair.
- O estouro é percebido quando o app volta ao primeiro plano (para agir dentro
  de outros apps seria preciso `DeviceActivity`).

### Rebloqueio ao voltar
`RootView` distingue duas situações ao voltar do segundo plano:
- a criança estava dentro de um app liberado → volta direto (sem senha);
- a criança saiu por conta própria (Tela Inicial, multitarefa) → pede a senha.

---

## Acesso Guiado: o bloqueio que falta

No iPad (uma vez só):

1. **Ajustes › Acessibilidade › Acesso Guiado** → ativar.
2. **Ajustes › Acessibilidade › Atalho de Acessibilidade** → marcar Acesso Guiado
   (opcional, deixa o acionamento mais rápido).
3. Defina um **código do Acesso Guiado diferente** da senha parental.
4. Abra o Modo Criança, toque em **Iniciar modo criança**.
5. **Três cliques no botão lateral** (ou botão de Início) → **Opções** →
   desmarque *Sair do Acesso Guiado* → **Iniciar**.
6. Para sair: três cliques, código do Acesso Guiado, **Encerrar**.

Com isso a criança não sai do app, não vê a Tela Inicial e não abre nada além dos
tiles. O teto de volume passa a valer porque o app está sempre em primeiro plano.

## Tempo de Uso: o bloqueio dos outros apps

**Ajustes › Tempo de Uso › Limites de Apps** permite bloquear apps/categorias com
senha. Combine com o Acesso Guiado para cobrir os dois lados: o app limita o que
a criança vê; o Tempo de Uso limita o que ela conseguiria abrir por fora.

## Escola / instituição

Para vários iPads, o caminho é **MDM com Modo App Único (Single App Mode)**:
o aparelho inicia direto neste app, sem botões, sem Tela Inicial e sem saída.
É o único cenário realmente à prova de criança.

---

## Segurança e modelo de ameaça

O que este app protege: uma criança com o iPad na mão, sem conhecimento técnico,
tentando sair do modo criança, trocar o volume ou ganhar mais tempo.

O que ele **não** protege: alguém com o iPad desbloqueado e acesso a Ajustes
(pode apagar o app), um iPad com jailbreak, ou um adulto que saiba a senha.

Boas práticas já aplicadas:
- senha nunca em texto puro, só o hash PBKDF2 no Keychain;
- `ThisDeviceOnly` (sem backup/migração);
- bloqueio progressivo persistente;
- o app sempre inicia na tela de senha (não existe "sessão de pais" salva);
- sair do modo criança exige senha, e a senha também protege o "Tempo esgotado".

Recomendações de operação:
- use um PIN de 6 dígitos, diferente do código do Acesso Guiado;
- ative o Acesso Guiado antes de entregar o iPad;
- configure o Tempo de Uso como segunda camada.

---

## Checklist de teste (no iPad real)

- [ ] Criar senha, fechar e reabrir o app → pede senha.
- [ ] Senha errada 5× → bloqueio de 30 s, contando na tela.
- [ ] Face ID libera o painel (quando configurado).
- [ ] Liberar YouTube e abrir pela tela da criança.
- [ ] Esquema inválido (ex.: `xyz`) → alerta explicativo.
- [ ] Volume acima do teto → volta sozinho em < 1 s; botão físico insiste e é corrigido.
- [ ] Limite de 1 min → overlay “Tempo esgotado” e saída só com senha.
- [ ] Voltar de um app liberado → não pede senha.
- [ ] Sair pelo botão Início e voltar → pede senha.
- [ ] Acesso Guiado ativo → três cliques não saem sem o código.

---

## Problemas conhecidos

### O app abre e fecha na hora

Log de crash típico (`bug_type 309`, `termination: DYLD / Library missing`):

```
"osVersion": { "train": "iPhone OS 16.6", "build": "20G75" },
"termination": {
  "namespace": "DYLD", "indicator": "Library missing",
  "reasons": ["Library not loaded: /usr/lib/swift/libswiftObservation.dylib",
              "built for iOS 17.0 which is newer than running OS"]
}
```

**Causa:** build com deployment target 17 rodando em iPadOS 16. O framework
`Observation` (`@Observable`, `@Environment(Tipo.self)`) só existe a partir do
iOS 17, e o `dyld` aborta **antes** de qualquer código do app rodar.

**Estado atual:** corrigido. O alvo é **16.0** e o app usa `ObservableObject` +
`@EnvironmentObject` (funciona de 16.0 a 26). Se o erro voltar:

1. `project.yml` → `deploymentTarget: "16.0"`;
2. nenhum `@Observable`, `@Environment(Tipo.self)` ou `.onChange(of:) { _, novo in }`
   no código;
3. versão do iPad em **Ajustes › Geral › Sobre** (precisa ser ≥ 16.0).

### O `.app` tem só ~250 KB

Normal. O runtime Swift/SwiftUI e as frameworks do sistema ficam no iPad, não
dentro do pacote. Tamanho não indica build quebrado.

### Ícone em branco na Tela Inicial

O `AppIcon` está vazio de propósito; é só adicionar um PNG 1024×1024 em
`Assets.xcassets/AppIcon.appiconset`.

---

## Próximos passos possíveis

1. **Family Controls** (`FamilyControls` + `ManagedSettings`): com o entitlement
   aprovado pela Apple, dá para aplicar *shield* real nos apps não liberados e
   usar `FamilyActivityPicker` em vez do catálogo fixo.
2. **DeviceActivity**: monitorar o uso dentro de outros apps e agir no meio da
   sessão, não só quando o app volta ao primeiro plano.
3. **App Group + iCloud**: sincronizar configurações entre iPads da família.
4. **Relatório semanal** para os pais (tempo por app, tentativas de saída).
5. **Ícone e tela de abertura** próprios (o `AppIcon` está vazio de propósito).
