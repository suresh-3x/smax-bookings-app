import Foundation

struct Team: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let name: String?
    let slug: String?
    let bio: String?
    let logoUrl: String?
    let members: [TeamMember]?
    let isOrganization: Bool?
    let parentId: Int?

    var displayName: String { name ?? "Unnamed Team" }

    var memberCount: Int { members?.count ?? 0 }
}

struct TeamMember: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let name: String?
    let email: String?
    let role: String?
    let avatarUrl: String?
    let accepted: Bool?

    var displayName: String { name ?? email ?? "Unknown" }

    var roleDisplayName: String {
        switch role?.uppercased() {
        case "OWNER": return "Owner"
        case "ADMIN": return "Admin"
        case "MEMBER": return "Member"
        default: return role ?? "Member"
        }
    }
}
