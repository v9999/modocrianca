import SwiftUI

@main
struct ModoCriancaApp: App {
    @State private var store = SettingsStore()
    @State private var auth = ParentalAuth()
    @State private var volume = VolumeCapController()
    @State private var usage = UsageTracker()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .environment(auth)
                .environment(volume)
                .environment(usage)
                .tint(Theme.accent)
        }
    }
}
