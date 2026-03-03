import Foundation

final class BookingsService: Sendable {
    private let client: CalAPIClient

    init(client: CalAPIClient) {
        self.client = client
    }

    func fetchBookings(status: String? = nil, take: Int = Constants.Defaults.bookingsPageSize, skip: Int = 0) async throws -> [Booking] {
        return try await client.request(.listBookings(status: status, take: take, skip: skip))
    }

    func getBooking(uid: String) async throws -> Booking {
        return try await client.request(.getBooking(uid: uid))
    }

    func cancelBooking(uid: String, reason: String? = nil) async throws -> Booking {
        return try await client.request(.cancelBooking(uid: uid, reason: reason))
    }

    func confirmBooking(uid: String) async throws -> Booking {
        return try await client.request(.confirmBooking(uid: uid))
    }

    func declineBooking(uid: String, reason: String) async throws -> Booking {
        return try await client.request(.declineBooking(uid: uid, reason: reason))
    }

    func rescheduleBooking(uid: String, newStart: String, reason: String? = nil) async throws -> Booking {
        return try await client.request(.rescheduleBooking(uid: uid, start: newStart, reason: reason))
    }
}
