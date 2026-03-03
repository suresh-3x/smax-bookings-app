import Foundation

final class SchedulesService: Sendable {
    private let client: CalAPIClient

    init(client: CalAPIClient) {
        self.client = client
    }

    func fetchSchedules() async throws -> [Schedule] {
        return try await client.request(.listSchedules)
    }

    func getSchedule(id: Int) async throws -> Schedule {
        return try await client.request(.getSchedule(id: id))
    }

    func createSchedule(_ request: CreateScheduleRequest) async throws -> Schedule {
        return try await client.request(.createSchedule(body: request))
    }

    func updateSchedule(id: Int, _ request: UpdateScheduleRequest) async throws -> Schedule {
        return try await client.request(.updateSchedule(id: id, body: request))
    }

    func deleteSchedule(id: Int) async throws {
        try await client.requestVoid(.deleteSchedule(id: id))
    }
}
