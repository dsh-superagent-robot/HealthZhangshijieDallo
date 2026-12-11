// Architecture: FunctionalCoreShell
// Layer: Data

import Foundation
import CommonCrypto
import Security

enum SubscriptionHZCipher {
    private static let keychainHZService = "com.hearts.healthy.spark.subscription"
    private static let keychainHZAccount = "subscriptionHZKey"

    static func sealHZ(_ dataHZValue: Data) throws -> Data {
        let keyHZValue = try loadKeyHZ()
        var ivHZValue = Data(count: 16)
        let randomStatusHZValue = ivHZValue.withUnsafeMutableBytes { bufferHZValue in
            SecRandomCopyBytes(kSecRandomDefault, 16, bufferHZValue.baseAddress!)
        }
        guard randomStatusHZValue == errSecSuccess else { throw AppHZError.corruptHZData }
        var cipherHZValue = Data(count: dataHZValue.count + kCCBlockSizeAES128)
        var outLengthHZValue = 0
        let statusHZValue = cipherHZValue.withUnsafeMutableBytes { cipherBufferHZValue in
            dataHZValue.withUnsafeBytes { dataBufferHZValue in
                ivHZValue.withUnsafeBytes { ivBufferHZValue in
                    keyHZValue.withUnsafeBytes { keyBufferHZValue in
                        CCCrypt(
                            CCOperation(kCCEncrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(kCCOptionPKCS7Padding),
                            keyBufferHZValue.baseAddress, keyHZValue.count,
                            ivBufferHZValue.baseAddress,
                            dataBufferHZValue.baseAddress, dataHZValue.count,
                            cipherBufferHZValue.baseAddress, cipherBufferHZValue.count, &outLengthHZValue
                        )
                    }
                }
            }
        }
        guard statusHZValue == CCCryptorStatus(kCCSuccess) else { throw AppHZError.corruptHZData }
        cipherHZValue.removeSubrange(outLengthHZValue..<cipherHZValue.count)
        var payloadHZValue = Data()
        payloadHZValue.append(ivHZValue)
        var lengthHZValue = UInt32(cipherHZValue.count).bigEndian
        withUnsafeBytes(of: &lengthHZValue) { payloadHZValue.append(contentsOf: $0) }
        payloadHZValue.append(cipherHZValue)
        return payloadHZValue
    }

    static func openHZ(_ payloadHZValue: Data) throws -> Data {
        guard payloadHZValue.count > 20, payloadHZValue.count <= 1_048_576 else { throw AppHZError.corruptHZData }
        let ivHZValue = payloadHZValue.subdata(in: 0..<16)
        let lengthDataHZValue = payloadHZValue.subdata(in: 16..<20)
        let lengthHZValue = lengthDataHZValue.withUnsafeBytes { $0.load(as: UInt32.self).bigEndian }
        guard payloadHZValue.count >= 20 + Int(lengthHZValue) else { throw AppHZError.corruptHZData }
        let cipherHZValue = payloadHZValue.subdata(in: 20..<(20 + Int(lengthHZValue)))
        let keyHZValue = try loadKeyHZ()
        var plainHZValue = Data(count: cipherHZValue.count + kCCBlockSizeAES128)
        var outLengthHZValue = 0
        let statusHZValue = plainHZValue.withUnsafeMutableBytes { plainBufferHZValue in
            cipherHZValue.withUnsafeBytes { cipherBufferHZValue in
                ivHZValue.withUnsafeBytes { ivBufferHZValue in
                    keyHZValue.withUnsafeBytes { keyBufferHZValue in
                        CCCrypt(
                            CCOperation(kCCDecrypt), CCAlgorithm(kCCAlgorithmAES), CCOptions(kCCOptionPKCS7Padding),
                            keyBufferHZValue.baseAddress, keyHZValue.count,
                            ivBufferHZValue.baseAddress,
                            cipherBufferHZValue.baseAddress, cipherHZValue.count,
                            plainBufferHZValue.baseAddress, plainBufferHZValue.count, &outLengthHZValue
                        )
                    }
                }
            }
        }
        guard statusHZValue == CCCryptorStatus(kCCSuccess) else { throw AppHZError.corruptHZData }
        plainHZValue.removeSubrange(outLengthHZValue..<plainHZValue.count)
        return plainHZValue
    }

    private static func loadKeyHZ() throws -> Data {
        let queryHZValue: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainHZService,
            kSecAttrAccount as String: keychainHZAccount,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var resultHZValue: CFTypeRef?
        let statusHZValue = SecItemCopyMatching(queryHZValue as CFDictionary, &resultHZValue)
        if statusHZValue == errSecSuccess, let dataHZValue = resultHZValue as? Data, dataHZValue.count == 32 {
            return dataHZValue
        }
        var keyHZValue = Data(count: 32)
        let randomStatusHZValue = keyHZValue.withUnsafeMutableBytes { bufferHZValue in
            SecRandomCopyBytes(kSecRandomDefault, 32, bufferHZValue.baseAddress!)
        }
        guard randomStatusHZValue == errSecSuccess else { throw AppHZError.corruptHZData }
        let addHZValue: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainHZService,
            kSecAttrAccount as String: keychainHZAccount,
            kSecValueData as String: keyHZValue,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        ]
        SecItemDelete(addHZValue as CFDictionary)
        let addStatusHZValue = SecItemAdd(addHZValue as CFDictionary, nil)
        guard addStatusHZValue == errSecSuccess else { throw AppHZError.corruptHZData }
        return keyHZValue
    }
}

struct SubscriptionHZSealedDescription: Codable, Sendable {
    let subscriptionHZIdentifier: String
    let subscriptionHZExpiration: Date
    let subscriptionHZAutoRenews: Bool
    let subscriptionHZPurchaseType: String
    let subscriptionHZGraceDays: Int
    let subscriptionHZTrial: Bool
    let subscriptionHZPriceCents: Int
    let subscriptionHZCurrency: String
}

enum SubscriptionHZPayload {
    static func sealHZ(stateHZValue: SubscriptionHZState) throws -> Data? {
        guard let productIDHZValue = stateHZValue.subscriptionHZProductID,
              let expirationHZValue = stateHZValue.subscriptionHZExpirationDate else { return nil }
        let descriptionHZValue = SubscriptionHZSealedDescription(
            subscriptionHZIdentifier: productIDHZValue,
            subscriptionHZExpiration: expirationHZValue,
            subscriptionHZAutoRenews: stateHZValue.subscriptionHZAutoRenews,
            subscriptionHZPurchaseType: stateHZValue.subscriptionHZPurchaseType,
            subscriptionHZGraceDays: stateHZValue.subscriptionHZGraceDays,
            subscriptionHZTrial: stateHZValue.subscriptionHZTrial,
            subscriptionHZPriceCents: stateHZValue.subscriptionHZPriceCents ?? 0,
            subscriptionHZCurrency: stateHZValue.subscriptionHZCurrencyCode ?? "CNY"
        )
        let encoderHZValue = JSONEncoder()
        encoderHZValue.dateEncodingStrategy = .iso8601
        return try SubscriptionHZCipher.sealHZ(try encoderHZValue.encode(descriptionHZValue))
    }

    static func openHZ(payloadHZValue: Data) throws -> SubscriptionHZSealedDescription {
        let decoderHZValue = JSONDecoder()
        decoderHZValue.dateDecodingStrategy = .iso8601
        return try decoderHZValue.decode(SubscriptionHZSealedDescription.self, from: SubscriptionHZCipher.openHZ(payloadHZValue))
    }
}
