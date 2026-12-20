import SwiftUI

/// Ajuste do teto de volume + teste imediato no aparelho.
struct VolumeSettingsView: View {
    @EnvironmentObject private var store: SettingsStore
    @EnvironmentObject private var volume: VolumeCapController

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text("Volume máximo")
                        Spacer()
                        Text("\(Int((store.settings.volumeCap * 100).rounded()))%")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                    }
                    Slider(value: capBinding, in: 0.05...1.0, step: 0.05)
                        .tint(Theme.accent)
                    Text("Sugestão: 30% a 50% para crianças pequenas.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section {
                Button {
                    volume.applyOnce(cap: store.settings.volumeCap)
                    Haptics.success()
                } label: {
                    Label("Aplicar agora neste iPad", systemImage: "speaker.wave.2.fill")
                }

                LabeledContent("Volume atual do aparelho") {
                    Text("\(Int((volume.systemVolume * 100).rounded()))%")
                        .monospacedDigit()
                }
            } footer: {
                Text("O teto é aplicado ao iniciar o modo criança, ao abrir cada app e reaplicado sempre que o volume subir. Com outro app na frente, o controle passa para ele.")
            }

            Section {
                Label("Os botões físicos continuam funcionando: o app puxa o volume de volta em menos de um segundo.", systemImage: "exclamationmark.triangle")
                Label("Se um fone Bluetooth tiver controle próprio de volume, o teto pode não valer para ele.", systemImage: "airpods")
            } header: {
                Text("Limitações")
            }
            .font(.footnote)
        }
        .navigationTitle("Volume")
        .systemVolumeBridge(volume)
    }

    private var capBinding: Binding<Double> {
        Binding(
            get: { Double(store.settings.volumeCap) },
            set: { value in store.update { $0.volumeCap = Float(value) } }
        )
    }
}
