import MediaPlayer
import SwiftUI

/// Coloca um `MPVolumeView` invisível na hierarquia. Sem ele, não há como
/// alterar o volume do sistema.
struct SystemVolumeView: UIViewRepresentable {
    let controller: VolumeCapController

    func makeUIView(context: Context) -> MPVolumeView {
        let volumeView = MPVolumeView(frame: CGRect(x: 0, y: 0, width: 2, height: 2))
        volumeView.showsRouteButton = false
        volumeView.showsVolumeSlider = true
        volumeView.alpha = 0.01
        controller.attach(volumeView)
        return volumeView
    }

    func updateUIView(_ uiView: MPVolumeView, context: Context) {
        // O slider só existe depois do primeiro layout; tentamos de novo aqui.
        controller.attach(uiView)
    }
}

extension View {
    /// Instala o controle de volume invisível no fundo da tela.
    func systemVolumeBridge(_ controller: VolumeCapController) -> some View {
        background(
            SystemVolumeView(controller: controller)
                .frame(width: 2, height: 2)
                .opacity(0.01)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        )
    }
}
