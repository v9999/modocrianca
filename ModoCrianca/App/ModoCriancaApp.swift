import SwiftUI

@main
struct ModoCriancaApp: App {
    @StateObject private var store = SettingsStore()
    @StateObject private var auth = ParentalAuth()
    @StateObject private var volume = VolumeCapController()
    @StateObject private var usage = UsageTracker()
    @StateObject private var guidedAccess = GuidedAccessController()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environmentObject(auth)
                .environmentObject(volume)
                .environmentObject(usage)
                .environmentObject(guidedAccess)
                .tint(Theme.accent)
        }
    }
}
