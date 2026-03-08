import Foundation

struct ConnectedCalendar: Codable, Identifiable, Sendable, Hashable {
    let credentialId: Int
    let integration: CalendarIntegration?
    let primary: CalendarInfo?
    let calendars: [CalendarInfo]?

    var id: Int { credentialId }

    var integrationName: String {
        integration?.name ?? integration?.type ?? "Unknown Calendar"
    }
}

struct CalendarIntegration: Codable, Sendable, Hashable {
    let type: String?
    let name: String?
    let imageSrc: String?
}

struct CalendarInfo: Codable, Identifiable, Sendable, Hashable {
    let externalId: String
    let name: String?
    let isSelected: Bool?
    let readOnly: Bool?
    let credentialId: Int?
    let integrationTitle: String?

    var id: String { externalId }
    var displayName: String { name ?? externalId }
}

struct BusyTime: Codable, Sendable, Hashable {
    let start: String?
    let end: String?
    let title: String?
    let source: String?
}
