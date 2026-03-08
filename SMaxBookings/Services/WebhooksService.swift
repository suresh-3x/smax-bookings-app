import Foundation

final class WebhooksService: Sendable {
    private let client: CalAPIClient

    init(client: CalAPIClient) {
        self.client = client
    }

    func fetchWebhooks() async throws -> [Webhook] {
        return try await client.request(.listWebhooks)
    }

    func getWebhook(id: String) async throws -> Webhook {
        return try await client.request(.getWebhook(id: id))
    }

    func createWebhook(_ request: CreateWebhookRequest) async throws -> Webhook {
        return try await client.request(.createWebhook(body: request))
    }

    func updateWebhook(id: String, _ request: UpdateWebhookRequest) async throws -> Webhook {
        return try await client.request(.updateWebhook(id: id, body: request))
    }

    func deleteWebhook(id: String) async throws {
        try await client.requestVoid(.deleteWebhook(id: id))
    }
}
