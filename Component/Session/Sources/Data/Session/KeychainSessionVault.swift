public import Foundation
import Security

public struct KeychainSessionVault: SessionVault {
    public struct Refused: Error, Equatable, CustomStringConvertible {
        public let status: OSStatus

        public var description: String {
            "the Keychain answered with status \(status)"
        }
    }

    private let service: String
    private let account = "session.current"

    public init(service: String) {
        self.service = service
    }

    public func read() -> Data? {
        var query = item
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var found: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &found) == errSecSuccess else { return nil }
        return found as? Data
    }

    public func write(_ data: Data) throws {
        SecItemDelete(item as CFDictionary)
        var attributes = item
        attributes[kSecValueData as String] = data
        attributes[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        let status = SecItemAdd(attributes as CFDictionary, nil)
        guard status == errSecSuccess else { throw Refused(status: status) }
    }

    public func remove() {
        SecItemDelete(item as CFDictionary)
    }

    private var item: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
    }
}
