import Foundation
import SwiftUI

@MainActor
final class WebhooksViewModel: ObservableObject {
    @Published var webhooks: [Webhook] = []
    @Published var isLoading = false
    @Published var error: CalAPIError?

    private let service: WebhooksService

    init(service: WebhooksService) {
        self.service = service
    }

    func loadWebhooks() async {
        isLoading = true
        error = nil
        do {
            webhooks = try await service.fetchWebhooks()
        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }
        isLoading = false
    }

    func deleteWebhook(_ webhook: Webhook) async {
        do {
            try await service.deleteWebhook(id: webhook.id)
            webhooks.removeAll { $0.id == webhook.id }
        } catch {
            self.error = error as? CalAPIError ?? .networkError(error.localizedDescription)
        }
    }

    func toggleWebhook(_ webhook: Webhook) async {
        let request = UpdateWebhookRequest(active: !(webhook.active ?? true))
        do {
            let updated = try await service.updateWebhook(id: webhook.id, request)
            if let index = webhooks.firstIndex(where: { $0.id == webhook.id }) {
                webhooks[index] = updated
            }
        } catch {
            self.error = error as? CalAPIError ?? .networkError(error.localizedDescription)
        }
    }

    func refresh() async {
        await loadWebhooks()
    }
}
