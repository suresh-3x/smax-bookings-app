import Foundation

final class UserService: Sendable {
    private let client: CalAPIClient

    init(client: CalAPIClient) {
        self.client = client
    }

    func fetchProfile() async throws -> User {
        return try await client.request(.me)
    }
}
