import Foundation

struct EventType: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let title: String
    let slug: String
    let description: String?
    let lengthInMinutes: Int?
    let locations: [EventTypeLocation]?
    let bookingUrl: String?
    let hidden: Bool?
    let scheduleId: Int?
    let ownerId: Int?
    let price: Double?
    let currency: String?
    let minimumBookingNotice: Int?
    let beforeEventBuffer: Int?
    let afterEventBuffer: Int?
    let slotInterval: Int?
    let disableGuests: Bool?
    let requiresConfirmation: Bool?
    let color: EventTypeColor?
    let seats: EventTypeSeats?
    let recurrence: EventTypeRecurrence?
    let users: [EventTypeUser]?

    var durationText: String {
        guard let mins = lengthInMinutes else { return "—" }
        if mins >= 60 {
            let hours = mins / 60
            let remainder = mins % 60
            return remainder > 0 ? "\(hours)h \(remainder)m" : "\(hours)h"
        }
        return "\(mins) min"
    }

    var isVisible: Bool { !(hidden ?? false) }
}

struct EventTypeLocation: Codable, Sendable, Hashable {
    let type: String?
    let address: String?
    let link: String?
    let displayLocationPublicly: Bool?
}

struct EventTypeColor: Codable, Sendable, Hashable {
    let darkThemeHex: String?
    let lightThemeHex: String?
}

struct EventTypeSeats: Codable, Sendable, Hashable {
    let seatsPerTimeSlot: Int?
    let showAttendeeInfo: Bool?
    let showAvailabilityCount: Bool?
}

struct EventTypeRecurrence: Codable, Sendable, Hashable {
    let frequency: String?
    let interval: Int?
    let count: Int?
}

struct EventTypeUser: Codable, Sendable, Hashable {
    let id: Int?
    let name: String?
    let email: String?
    let avatarUrl: String?
}

// MARK: - Request Models

struct CreateEventTypeRequest: Encodable, Sendable {
    let title: String
    let slug: String
    let lengthInMinutes: Int
    var description: String?
    var scheduleId: Int?
    var hidden: Bool?
    var locations: [EventTypeLocation]?
    var slotInterval: Int?
    var minimumBookingNotice: Int?
    var beforeEventBuffer: Int?
    var afterEventBuffer: Int?
    var disableGuests: Bool?
    var requiresConfirmation: Bool?
    var seats: EventTypeSeats?
    var recurrence: EventTypeRecurrence?
}

struct UpdateEventTypeRequest: Encodable, Sendable {
    var title: String?
    var slug: String?
    var lengthInMinutes: Int?
    var description: String?
    var scheduleId: Int?
    var hidden: Bool?
    var slotInterval: Int?
    var minimumBookingNotice: Int?
    var beforeEventBuffer: Int?
    var afterEventBuffer: Int?
    var disableGuests: Bool?
    var requiresConfirmation: Bool?
    var seats: EventTypeSeats?
    var recurrence: EventTypeRecurrence?
    var locations: [EventTypeLocation]?
}
