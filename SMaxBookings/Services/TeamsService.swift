import Foundation

final class TeamsService: Sendable {
    private let client: CalAPIClient

    init(client: CalAPIClient) {
        self.client = client
    }

    func fetchTeams(orgId: Int) async throws -> [Team] {
        return try await client.request(.listTeams(orgId: orgId))
    }

    func getTeam(orgId: Int, teamId: Int) async throws -> Team {
        return try await client.request(.getTeam(orgId: orgId, teamId: teamId))
    }
}
