import Foundation
import SwiftUI

@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var baseURL: String = ""
    @Published var apiKey: String = ""
    @Published var isValidating = false
    @Published var validationError: String?
    @Published var validationSuccess = false
    @Published var validatedUser: User?

    private let authService: AuthenticationService

    init(authService: AuthenticationService) {
        self.authService = authService
        self.baseURL = authService.baseURL ?? ""
        self.apiKey = authService.apiKey ?? ""
    }

    var isValid: Bool {
        !baseURL.trimmed.isEmpty && !apiKey.trimmed.isEmpty
    }

    var isURLValid: Bool {
        baseURL.trimmed.isValidURL
    }

    func saveAndValidate() async {
        isValidating = true
        validationError = nil
        validationSuccess = false

        guard baseURL.trimmed.isValidURL else {
            validationError = "Invalid URL. Enter a valid server address (e.g. localhost:3000 or https://cal.example.com)."
            isValidating = false
            return
        }

        authService.configure(baseURL: baseURL.trimmed, apiKey: apiKey.trimmed)

        do {
            let user = try await authService.validateConnection()
            validatedUser = user
            validationSuccess = true
        } catch {
            validationError = error.localizedDescription
        }

        isValidating = false
    }

    func disconnect() {
        authService.clearConfiguration()
        baseURL = ""
        apiKey = ""
        validationSuccess = false
        validatedUser = nil
    }
}
