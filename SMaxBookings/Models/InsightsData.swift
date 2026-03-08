import Foundation

struct InsightsData: Codable, Sendable {
    let totalBookings: Int?
    let completedBookings: Int?
    let cancelledBookings: Int?
    let noShowBookings: Int?
    let averageRating: Double?
    let popularEventTypes: [PopularEventType]?
    let bookingsByDay: [BookingsByDay]?
}

struct PopularEventType: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let title: String?
    let slug: String?
    let count: Int?
}

struct BookingsByDay: Codable, Identifiable, Sendable, Hashable {
    let date: String
    let count: Int

    var id: String { date }
}
