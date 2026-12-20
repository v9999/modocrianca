import UIKit

/// Abre outro app via esquema de URL.
///
/// `UIApplication.open` não exige declaração em `LSApplicationQueriesSchemes`
/// (só `canOpenURL` exige), então aqui basta tratar o callback de sucesso/falha.
@MainActor
enum AppLauncher {
    static func open(_ app: AllowedApp) async -> Bool {
        guard let url = app.url else { return false }
        return await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            UIApplication.shared.open(url, options: [:]) { success in
                continuation.resume(returning: success)
            }
        }
    }
}
