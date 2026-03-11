import Foundation
import Security
import SwiftUI

@MainActor
final class CredentialsService: ObservableObject {
    static let shared = CredentialsService()

    @Published var hasCredentials: Bool = false

    private static let serviceName = "com.skogen.sanity"
    private static let tokenAccount = "sanity-api-token"

    init() {
        hasCredentials = token != nil
    }

    var token: String? {
        read(account: Self.tokenAccount)
    }

    func saveToken(_ value: String) {
        save(account: Self.tokenAccount, value: value)
        hasCredentials = true
    }

    func deleteToken() {
        delete(account: Self.tokenAccount)
        hasCredentials = false
    }

    // MARK: - Keychain Operations

    private func save(account: String, value: String) {
        guard let data = value.data(using: .utf8) else { return }

        // Delete existing item first
        delete(account: account)

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.serviceName,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlocked,
        ]

        SecItemAdd(query as CFDictionary, nil)
    }

    private func read(account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.serviceName,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let data = result as? Data,
              let string = String(data: data, encoding: .utf8)
        else {
            return nil
        }

        return string
    }

    private func delete(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: Self.serviceName,
            kSecAttrAccount as String: account,
        ]

        SecItemDelete(query as CFDictionary)
    }
}
