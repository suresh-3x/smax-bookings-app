import Foundation

struct Schedule: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let ownerId: Int?
    let name: String
    let timeZone: String?
    let availability: [AvailabilitySlot]?
    let isDefault: Bool?
    let overrides: [AvailabilityOverride]?

    var availabilitySummary: String {
        guard let slots = availability, !slots.isEmpty else { return "No availability set" }
        let allDays = slots.flatMap { $0.days ?? [] }
        let uniqueDays = Array(Set(allDays)).sorted { dayOrder($0) < dayOrder($1) }
        if uniqueDays.count == 5 && !uniqueDays.contains("Saturday") && !uniqueDays.contains("Sunday") {
            if let first = slots.first {
                return "Mon–Fri, \(first.startTime ?? "?") – \(first.endTime ?? "?")"
            }
        }
        let abbreviated = uniqueDays.map { String($0.prefix(3)) }.joined(separator: ", ")
        if let first = slots.first {
            return "\(abbreviated), \(first.startTime ?? "?") – \(first.endTime ?? "?")"
        }
        return abbreviated
    }

    private func dayOrder(_ day: String) -> Int {
        let order = ["Monday": 0, "Tuesday": 1, "Wednesday": 2, "Thursday": 3, "Friday": 4, "Saturday": 5, "Sunday": 6]
        return order[day] ?? 7
    }
}

struct AvailabilitySlot: Codable, Sendable, Hashable {
    let days: [String]?
    let startTime: String?
    let endTime: String?
}

struct AvailabilityOverride: Codable, Sendable, Hashable {
    let date: String?
    let startTime: String?
    let endTime: String?
}

// MARK: - Request Models

struct CreateScheduleRequest: Encodable, Sendable {
    let name: String
    let timeZone: String
    let isDefault: Bool
    var availability: [AvailabilitySlotRequest]?
    var overrides: [AvailabilityOverrideRequest]?
}

struct UpdateScheduleRequest: Encodable, Sendable {
    var name: String?
    var timeZone: String?
    var isDefault: Bool?
    var availability: [AvailabilitySlotRequest]?
    var overrides: [AvailabilityOverrideRequest]?
}

struct AvailabilitySlotRequest: Encodable, Sendable {
    let days: [String]
    let startTime: String
    let endTime: String
}

struct AvailabilityOverrideRequest: Encodable, Sendable {
    let date: String
    let startTime: String
    let endTime: String
}
