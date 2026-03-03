import Foundation

struct Booking: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let uid: String
    let title: String
    let description: String?
    let status: BookingStatus
    let start: String
    let end: String
    let duration: Int?
    let hosts: [BookingHost]?
    let attendees: [BookingAttendee]?
    let location: String?
    let createdAt: String?
    let updatedAt: String?
    let cancellationReason: String?
    let reschedulingReason: String?
    let eventType: BookingEventType?
    let rating: Int?
    let absentHost: Bool?
    let meetingUrl: String?

    var startDate: Date? { Date.fromISO(start) }
    var endDate: Date? { Date.fromISO(end) }

    var formattedDateRange: String {
        guard let s = startDate, let e = endDate else {
            return "\(start) - \(end)"
        }
        let dayFmt = DateFormatter()
        dayFmt.dateStyle = .medium
        dayFmt.timeStyle = .none

        let timeFmt = DateFormatter()
        timeFmt.dateStyle = .none
        timeFmt.timeStyle = .short

        return "\(dayFmt.string(from: s)), \(timeFmt.string(from: s)) – \(timeFmt.string(from: e))"
    }

    var durationMinutes: Int {
        if let d = duration { return d }
        guard let s = startDate, let e = endDate else { return 0 }
        return Int(e.timeIntervalSince(s) / 60)
    }

    var attendeeNames: String {
        guard let attendees = attendees, !attendees.isEmpty else { return "No attendees" }
        return attendees.map(\.name).joined(separator: ", ")
    }
}

enum BookingStatus: String, Codable, Sendable, CaseIterable, Hashable {
    case accepted
    case pending
    case cancelled
    case rejected
    case rescheduled

    var displayName: String { rawValue.capitalized }
}

struct BookingHost: Codable, Sendable, Hashable {
    let id: Int?
    let name: String?
    let email: String?
    let timeZone: String?
}

struct BookingAttendee: Codable, Identifiable, Sendable, Hashable {
    let name: String
    let email: String
    let timeZone: String?
    let language: String?
    let absent: Bool?

    var id: String { email }
}

struct BookingEventType: Codable, Sendable, Hashable {
    let id: Int?
    let slug: String?
    let title: String?
}
