import Foundation
import SwiftUI

@MainActor
final class WebhookFormViewModel: ObservableObject {
    @Published var subscriberUrl = ""
    @Published var selectedTriggers: Set<String> = ["BOOKING_CREATED"]
    @Published var active = true
    @Published var secret = ""

    @Published var isSaving = false
    @Published var error: String?
    @Published var didSaveSuccessfully = false

    let editingWebhook: Webhook?
    private let service: WebhooksService

    var isEditing: Bool { editingWebhook != nil }
    var isValid: Bool { subscriberUrl.trimmed.isValidURL && !selectedTriggers.isEmpty }

    static let availableTriggers = [
        ("BOOKING_CREATED", "Booking Created"),
        ("BOOKING_RESCHEDULED", "Booking Rescheduled"),
        ("BOOKING_CANCELLED", "Booking Cancelled"),
        ("MEETING_STARTED", "Meeting Started"),
        ("MEETING_ENDED", "Meeting Ended"),
        ("RECORDING_READY", "Recording Ready")
    ]

    init(webhook: Webhook? = nil, service: WebhooksService) {
        self.editingWebhook = webhook
        self.service = service

        if let wh = webhook {
            self.subscriberUrl = wh.subscriberUrl
            self.active = wh.active ?? true
            self.secret = wh.secret ?? ""
            if let triggers = wh.eventTriggers {
                self.selectedTriggers = Set(triggers)
            }
        }
    }

    func save() async {
        guard isValid else {
            error = "Please enter a valid URL and select at least one trigger."
            return
        }
        isSaving = true
        error = nil
        do {
            if let existing = editingWebhook {
                let request = UpdateWebhookRequest(
                    subscriberUrl: subscriberUrl.trimmed,
                    eventTriggers: Array(selectedTriggers),
                    active: active,
                    secret: secret.trimmed.isEmpty ? nil : secret.trimmed
                )
                _ = try await service.updateWebhook(id: existing.id, request)
            } else {
                let request = CreateWebhookRequest(
                    subscriberUrl: subscriberUrl.trimmed,
                    eventTriggers: Array(selectedTriggers),
                    active: active,
                    secret: secret.trimmed.isEmpty ? nil : secret.trimmed
                )
                _ = try await service.createWebhook(request)
            }
            didSaveSuccessfully = true
        } catch {
            self.error = error.localizedDescription
        }
        isSaving = false
    }
}
