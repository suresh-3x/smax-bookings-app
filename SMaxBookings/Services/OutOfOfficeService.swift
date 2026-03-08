import Foundation

final class OutOfOfficeService: Sendable {
    private let client: CalAPIClient

    init(client: CalAPIClient) {
        self.client = client
    }

    func fetchEntries() async throws -> [OutOfOfficeEntry] {
        return try await client.request(.listOutOfOffice)
    }

    func createEntry(_ request: CreateOutOfOfficeRequest) async throws -> OutOfOfficeEntry {
        return try await client.request(.createOutOfOffice(body: request))
    }

    func deleteEntry(id: Int) async throws {
        try await client.requestVoid(.deleteOutOfOffice(id: id))
    }
}
