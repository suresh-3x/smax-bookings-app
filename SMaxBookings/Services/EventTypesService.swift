import Foundation

final class EventTypesService: Sendable {
    private let client: CalAPIClient

    init(client: CalAPIClient) {
        self.client = client
    }

    func fetchEventTypes() async throws -> [EventType] {
        return try await client.request(.listEventTypes)
    }

    func getEventType(id: Int) async throws -> EventType {
        return try await client.request(.getEventType(id: id))
    }

    func createEventType(_ request: CreateEventTypeRequest) async throws -> EventType {
        return try await client.request(.createEventType(body: request))
    }

    func updateEventType(id: Int, _ request: UpdateEventTypeRequest) async throws -> EventType {
        return try await client.request(.updateEventType(id: id, body: request))
    }

    func deleteEventType(id: Int) async throws -> EventType {
        return try await client.request(.deleteEventType(id: id))
    }
}
