import Foundation

struct Webhook: Codable, Identifiable, Sendable, Hashable {
    let id: String
    let subscriberUrl: String
    let active: Bool?
    let eventTriggers: [String]?
    let payloadTemplate: String?
    let secret: String?
    let createdAt: String?

    var displayName: String {
        if let url = URL(string: subscriberUrl) {
            return url.host ?? subscriberUrl
        }
        return subscriberUrl
    }

    var triggersSummary: String {
        guard let triggers = eventTriggers, !triggers.isEmpty else { return "No triggers" }
        return triggers.map { trigger in
            trigger.replacingOccurrences(of: "_", with: " ").capitalized
        }.joined(separator: ", ")
    }

    var isActive: Bool { active ?? true }
}

// MARK: - Request Models

struct CreateWebhookRequest: Encodable, Sendable {
    let subscriberUrl: String
    let eventTriggers: [String]
    var active: Bool?
    var payloadTemplate: String?
    var secret: String?
}

struct UpdateWebhookRequest: Encodable, Sendable {
    var subscriberUrl: String?
    var eventTriggers: [String]?
    var active: Bool?
    var payloadTemplate: String?
    var secret: String?
}
