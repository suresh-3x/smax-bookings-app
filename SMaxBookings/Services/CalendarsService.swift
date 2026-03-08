import Foundation

final class CalendarsService: Sendable {
    private let client: CalAPIClient

    init(client: CalAPIClient) {
        self.client = client
    }

    func fetchConnectedCalendars() async throws -> [ConnectedCalendar] {
        return try await client.request(.listCalendars)
    }

    func fetchBusyTimes(dateFrom: String, dateTo: String, timeZone: String) async throws -> [BusyTime] {
        return try await client.request(.busyTimes(dateFrom: dateFrom, dateTo: dateTo, timeZone: timeZone))
    }
}
