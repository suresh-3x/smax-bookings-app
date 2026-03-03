import Foundation
import SwiftUI

@MainActor
final class AuthenticationService: ObservableObject {
    @Published var baseURL: String?
    @Published var apiKey: String?
    @Published var currentUser: User?

    private let keychainHelper = KeychainHelper()

    var isConfigured: Bool {
        guard let url = baseURL, let key = apiKey else { return false }
        return !url.isEmpty && !key.isEmpty
    }

    var maskedAPIKey: String {
        guard let key = apiKey, key.count > 8 else { return "Not set" }
        let prefix = String(key.prefix(4))
        let suffix = String(key.suffix(4))
        return "\(prefix)••••\(suffix)"
    }

    init() {
        self.baseURL = UserDefaults.standard.string(forKey: Constants.UserDefaultsKeys.baseURL)
        self.apiKey = keychainHelper.read(key: Constants.Keychain.apiKeyAccount)
    }

    func configure(baseURL: String, apiKey: String) {
        let normalizedURL = baseURL.normalizedURL
        self.baseURL = normalizedURL
        self.apiKey = apiKey.trimmed

        UserDefaults.standard.set(normalizedURL, forKey: Constants.UserDefaultsKeys.baseURL)
        keychainHelper.save(key: Constants.Keychain.apiKeyAccount, value: apiKey.trimmed)
    }

    func clearConfiguration() {
        self.baseURL = nil
        self.apiKey = nil
        self.currentUser = nil

        UserDefaults.standard.removeObject(forKey: Constants.UserDefaultsKeys.baseURL)
        keychainHelper.delete(key: Constants.Keychain.apiKeyAccount)
    }

    func validateConnection() async throws -> User {
        guard isConfigured else { throw CalAPIError.notConfigured }
        let client = CalAPIClient(authService: self)
        let user: User = try await client.request(.me)
        self.currentUser = user
        return user
    }
}
