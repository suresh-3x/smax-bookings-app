import Foundation

struct User: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let username: String?
    let email: String
    let name: String?
    let avatarUrl: String?
    let bio: String?
    let timeFormat: Int?
    let defaultScheduleId: Int?
    let weekStart: String?
    let timeZone: String?
    let organizationId: Int?
    let organization: UserOrganization?

    var displayName: String {
        name ?? username ?? email
    }

    var initials: String {
        let parts = displayName.split(separator: " ")
        if parts.count >= 2 {
            return String(parts[0].prefix(1) + parts[1].prefix(1)).uppercased()
        }
        return String(displayName.prefix(2)).uppercased()
    }
}

struct UserOrganization: Codable, Sendable, Hashable {
    let isPlatform: Bool?
    let id: Int?
}
