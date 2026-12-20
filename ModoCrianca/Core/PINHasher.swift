import Foundation
import Security
import CommonCrypto

/// Derivação da senha parental com PBKDF2-HMAC-SHA256.
///
/// Um PIN de 6 dígitos tem só 1 milhão de combinações, então o que realmente
/// protege é: (a) custo alto por tentativa, (b) limite de tentativas e
/// (c) Keychain com `WhenUnlockedThisDeviceOnly`.
enum PINHasher {
    static let defaultIterations: UInt32 = 200_000
    static let saltLength = 16
    static let hashLength = 32

    static func makeSalt() -> Data {
        var bytes = [UInt8](repeating: 0, count: saltLength)
        let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return status == errSecSuccess ? Data(bytes) : Data((0..<saltLength).map { _ in UInt8.random(in: 0...255) })
    }

    static func derive(pin: String, salt: Data, iterations: UInt32 = defaultIterations) -> Data {
        // Int8 porque CCKeyDerivationPBKDF espera UnsafePointer<Int8>.
        let password = pin.utf8.map { Int8(bitPattern: $0) }
        guard !password.isEmpty, !salt.isEmpty else { return Data() }

        var derived = Data(count: hashLength)
        let status = derived.withUnsafeMutableBytes { outBuf -> Int32 in
            salt.withUnsafeBytes { saltBuf -> Int32 in
                password.withUnsafeBufferPointer { pwdBuf -> Int32 in
                    CCKeyDerivationPBKDF(
                        CCPBKDFAlgorithm(kCCPBKDF2),
                        pwdBuf.baseAddress,
                        password.count,
                        saltBuf.bindMemory(to: UInt8.self).baseAddress,
                        salt.count,
                        CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256),
                        iterations,
                        outBuf.bindMemory(to: UInt8.self).baseAddress,
                        hashLength
                    )
                }
            }
        }

        return status == kCCSuccess ? derived : Data()
    }

    /// Comparação em tempo constante, para não vazar informação pelo tempo de resposta.
    static func constantTimeEquals(_ lhs: Data, _ rhs: Data) -> Bool {
        guard lhs.count == rhs.count else { return false }
        var difference: UInt8 = 0
        for (a, b) in zip(lhs, rhs) {
            difference |= a ^ b
        }
        return difference == 0
    }
}

/// Formato serializado da senha: [versão][iterações][saltLen][salt][hashLen][hash]
struct StoredPIN {
    let iterations: UInt32
    let salt: Data
    let hash: Data

    init(iterations: UInt32, salt: Data, hash: Data) {
        self.iterations = iterations
        self.salt = salt
        self.hash = hash
    }

    init?(blob: Data) {
        let bytes = [UInt8](blob)
        guard bytes.count > 7, bytes[0] == 1 else { return nil }

        let iterations = bytes[1..<5].reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
        let saltLength = Int(bytes[5])
        guard bytes.count >= 6 + saltLength + 1 else { return nil }

        let salt = Data(bytes[6..<(6 + saltLength)])
        let hashLength = Int(bytes[6 + saltLength])
        guard bytes.count >= 7 + saltLength + hashLength else { return nil }

        self.iterations = iterations
        self.salt = salt
        self.hash = Data(bytes[(7 + saltLength)..<(7 + saltLength + hashLength)])
    }

    func serialized() -> Data {
        var blob = Data()
        blob.append(UInt8(1))
        var bigEndianIterations = iterations.bigEndian
        withUnsafeBytes(of: &bigEndianIterations) { blob.append(contentsOf: $0) }
        blob.append(UInt8(salt.count))
        blob.append(salt)
        blob.append(UInt8(hash.count))
        blob.append(hash)
        return blob
    }
}
