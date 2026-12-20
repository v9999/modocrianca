import Combine
import Foundation
import LocalAuthentication

/// Senha parental: criação, verificação, bloqueio por tentativas e biometria.
final class ParentalAuth: ObservableObject {
    private static let pinAccount = "parental.pin.v2"
    private static let attemptsKey = "parental.failedAttempts"
    private static let lockoutKey = "parental.lockoutUntil"

    /// Tentativas erradas antes de cada punição.
    static let attemptsPerLockout = 5
    /// 6 dígitos é o mínimo recomendado; menos que 4 é recusado.
    static let minPINLength = 4
    static let maxPINLength = 6

    private let defaults: UserDefaults

    @Published private(set) var failedAttempts: Int
    @Published private(set) var lockoutUntil: Date?

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.failedAttempts = defaults.integer(forKey: Self.attemptsKey)
        let timestamp = defaults.double(forKey: Self.lockoutKey)
        self.lockoutUntil = timestamp > 0 ? Date(timeIntervalSince1970: timestamp) : nil
    }

    var hasPIN: Bool {
        KeychainStore.data(for: Self.pinAccount) != nil
    }

    var isLockedOut: Bool {
        guard let lockoutUntil else { return false }
        return lockoutUntil > Date()
    }

    var lockoutRemaining: Int {
        guard let lockoutUntil else { return 0 }
        return max(0, Int(lockoutUntil.timeIntervalSinceNow.rounded(.up)))
    }

    // MARK: - Senha

    @discardableResult
    func setPIN(_ pin: String) -> Bool {
        let clean = pin.trimmingCharacters(in: .whitespacesAndNewlines)
        guard clean.count >= Self.minPINLength, clean.allSatisfy(\.isNumber) else { return false }

        let salt = PINHasher.makeSalt()
        let hash = PINHasher.derive(pin: clean, salt: salt)
        guard hash.count == PINHasher.hashLength else { return false }

        let stored = StoredPIN(iterations: PINHasher.defaultIterations, salt: salt, hash: hash)
        guard KeychainStore.save(stored.serialized(), for: Self.pinAccount) else { return false }

        resetFailures()
        return true
    }

    func verify(_ pin: String) -> Bool {
        guard !isLockedOut else { return false }
        guard let blob = KeychainStore.data(for: Self.pinAccount),
              let stored = StoredPIN(blob: blob) else { return false }

        let candidate = PINHasher.derive(pin: pin, salt: stored.salt, iterations: stored.iterations)
        guard candidate.count == stored.hash.count else {
            registerFailure()
            return false
        }

        if PINHasher.constantTimeEquals(candidate, stored.hash) {
            resetFailures()
            return true
        }

        registerFailure()
        return false
    }

    func removePIN() {
        KeychainStore.delete(Self.pinAccount)
        resetFailures()
    }

    // MARK: - Biometria

    func canUseBiometrics() -> Bool {
        let context = LAContext()
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
    }

    func verifyWithBiometrics() async -> Bool {
        let context = LAContext()
        context.localizedCancelTitle = "Usar senha"
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return false
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Confirmar que um adulto está presente."
            )
            if success { resetFailures() }
            return success
        } catch {
            return false
        }
    }

    // MARK: - Controle de tentativas

    private func registerFailure() {
        failedAttempts += 1

        if failedAttempts % Self.attemptsPerLockout == 0 {
            let stage = max(1, failedAttempts / Self.attemptsPerLockout)
            let delay = min(300.0, 30.0 * pow(2.0, Double(stage - 1)))
            lockoutUntil = Date().addingTimeInterval(delay)
            defaults.set(lockoutUntil!.timeIntervalSince1970, forKey: Self.lockoutKey)
        }

        defaults.set(failedAttempts, forKey: Self.attemptsKey)
    }

    private func resetFailures() {
        failedAttempts = 0
        lockoutUntil = nil
        defaults.removeObject(forKey: Self.attemptsKey)
        defaults.removeObject(forKey: Self.lockoutKey)
    }
}
