import Foundation
import SwiftUI

enum ConnectionState {
    case unchecked
    case connecting
    case connected(User)
    case failed(String)
}

@MainActor
final class AuthenticationService: ObservableObject {
    @Published var baseURL: String?
    @Published var apiKey: String?
    @Published var currentUser: User?
    @Published var connectionState: ConnectionState = .unchecked

    private let keychainHelper = KeychainHelper()

    var isConfigured: Bool {
        guard let url = baseURL, let key = apiKey else { return false }
        return !url.isEmpty && !key.isEmpty
    }

    var isConnected: Bool {
        if case .connected = connectionState { return true }
        return false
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
        self.connectionState = .unchecked

        UserDefaults.standard.set(normalizedURL, forKey: Constants.UserDefaultsKeys.baseURL)
        keychainHelper.save(key: Constants.Keychain.apiKeyAccount, value: apiKey.trimmed)
    }

    func clearConfiguration() {
        self.baseURL = nil
        self.apiKey = nil
        self.currentUser = nil
        self.connectionState = .unchecked

        UserDefaults.standard.removeObject(forKey: Constants.UserDefaultsKeys.baseURL)
        keychainHelper.delete(key: Constants.Keychain.apiKeyAccount)
    }

    func validateConnection() async throws -> User {
        guard isConfigured else { throw CalAPIError.notConfigured }
        let client = CalAPIClient(authService: self)
        let user: User = try await client.request(.me)
        self.currentUser = user
        self.connectionState = .connected(user)
        return user
    }

    /// Called on app launch when credentials already exist in storage.
    /// Sets connectionState to .connecting, then .connected or .failed.
    func checkStoredConnection() async {
        guard isConfigured else {
            connectionState = .unchecked
            return
        }
        connectionState = .connecting
        do {
            let user = try await validateConnection()
            connectionState = .connected(user)
        } catch {
            connectionState = .failed(error.localizedDescription)
        }
    }
}
