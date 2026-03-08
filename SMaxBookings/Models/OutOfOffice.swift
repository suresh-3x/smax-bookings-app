import Foundation

struct OutOfOfficeEntry: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let userId: Int?
    let start: String
    let end: String
    let reason: OutOfOfficeReason?
    let notes: String?
    let toUserId: Int?
    let toUser: OutOfOfficeUser?
    let createdAt: String?

    var startDate: Date? { Date.fromISO(start) }
    var endDate: Date? { Date.fromISO(end) }

    var dateRangeText: String {
        let startStr = start.formattedAsDate
        let endStr = end.formattedAsDate
        return "\(startStr) – \(endStr)"
    }

    var isActive: Bool {
        guard let s = startDate, let e = endDate else { return false }
        let now = Date()
        return s <= now && now <= e
    }

    var isFuture: Bool {
        guard let s = startDate else { return false }
        return s > Date()
    }
}

struct OutOfOfficeReason: Codable, Sendable, Hashable {
    let id: Int?
    let emoji: String?
    let reason: String?

    var displayText: String {
        let emojiStr = emoji ?? ""
        let reasonStr = reason ?? "Out of office"
        return emojiStr.isEmpty ? reasonStr : "\(emojiStr) \(reasonStr)"
    }
}

struct OutOfOfficeUser: Codable, Sendable, Hashable {
    let id: Int?
    let username: String?
    let email: String?
    let name: String?
}

// MARK: - Request Models

struct CreateOutOfOfficeRequest: Encodable, Sendable {
    let start: String
    let end: String
    var reasonId: Int?
    var notes: String?
    var toUserId: Int?
}
