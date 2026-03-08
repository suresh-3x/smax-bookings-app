import Foundation
import SwiftUI

@MainActor
final class EventTypeFormViewModel: ObservableObject {
    @Published var title = ""
    @Published var slug = ""
    @Published var lengthInMinutes = 30
    @Published var description = ""
    @Published var hidden = false
    @Published var disableGuests = false
    @Published var scheduleId: Int?
    @Published var slotInterval: Int?
    @Published var minimumBookingNotice: Int = 0
    @Published var beforeEventBuffer = 0
    @Published var afterEventBuffer = 0

    // Confirmation
    @Published var requiresConfirmation = false

    // Locations
    @Published var locations: [EditableLocation] = []

    // Seats
    @Published var seatsEnabled = false
    @Published var seatsPerTimeSlot = 2
    @Published var showAttendeeInfo = false
    @Published var showAvailabilityCount = true

    // Recurrence
    @Published var recurringEnabled = false
    @Published var recurrenceFrequency = "weekly"
    @Published var recurrenceInterval = 1
    @Published var recurrenceCount = 12

    @Published var isSaving = false
    @Published var error: String?
    @Published var didSaveSuccessfully = false

    let editingEventType: EventType?
    private let service: EventTypesService

    var isEditing: Bool { editingEventType != nil }

    var isValid: Bool {
        !title.trimmed.isEmpty && !slug.trimmed.isEmpty && lengthInMinutes > 0
    }

    static let durationOptions = [15, 20, 25, 30, 45, 60, 90, 120]
    static let slotIntervalOptions: [Int?] = [nil, 5, 10, 15, 20, 30, 45, 60]
    static let bufferOptions = [0, 5, 10, 15, 30, 45, 60, 90, 120]
    static let noticeOptions = [0, 60, 120, 180, 360, 720, 1440, 2880, 10080]
    static let frequencyOptions = ["daily", "weekly", "monthly", "yearly"]

    static let locationTypes = [
        ("inPerson", "In Person", "mappin.and.ellipse"),
        ("link", "Link Meeting", "link"),
        ("phone", "Phone Call", "phone"),
        ("integrations:google:meet", "Google Meet", "video"),
        ("integrations:zoom", "Zoom", "video.fill"),
    ]

    init(eventType: EventType? = nil, service: EventTypesService) {
        self.editingEventType = eventType
        self.service = service

        if let et = eventType {
            self.title = et.title
            self.slug = et.slug
            self.lengthInMinutes = et.lengthInMinutes ?? 30
            self.description = et.description ?? ""
            self.hidden = et.hidden ?? false
            self.disableGuests = et.disableGuests ?? false
            self.scheduleId = et.scheduleId
            self.slotInterval = et.slotInterval
            self.minimumBookingNotice = et.minimumBookingNotice ?? 0
            self.beforeEventBuffer = et.beforeEventBuffer ?? 0
            self.afterEventBuffer = et.afterEventBuffer ?? 0
            self.requiresConfirmation = et.requiresConfirmation ?? false

            if let locs = et.locations {
                self.locations = locs.map { EditableLocation(type: $0.type ?? "inPerson", address: $0.address, link: $0.link) }
            }

            if let seats = et.seats, let count = seats.seatsPerTimeSlot, count > 0 {
                self.seatsEnabled = true
                self.seatsPerTimeSlot = count
                self.showAttendeeInfo = seats.showAttendeeInfo ?? false
                self.showAvailabilityCount = seats.showAvailabilityCount ?? true
            }

            if let rec = et.recurrence {
                self.recurringEnabled = true
                self.recurrenceFrequency = rec.frequency ?? "weekly"
                self.recurrenceInterval = rec.interval ?? 1
                self.recurrenceCount = rec.count ?? 12
            }
        }
    }

    func generateSlug() {
        slug = title.lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "[^a-z0-9-]", with: "", options: .regularExpression)
    }

    func addLocation() {
        locations.append(EditableLocation(type: "inPerson"))
    }

    func removeLocation(at index: Int) {
        guard locations.indices.contains(index) else { return }
        locations.remove(at: index)
    }

    static func slotIntervalLabel(_ value: Int?) -> String {
        guard let v = value else { return "Default (same as duration)" }
        return "\(v) min"
    }

    static func noticeLabel(_ minutes: Int) -> String {
        if minutes == 0 { return "No minimum" }
        if minutes < 60 { return "\(minutes) min" }
        if minutes < 1440 { return "\(minutes / 60) hour\(minutes / 60 > 1 ? "s" : "")" }
        return "\(minutes / 1440) day\(minutes / 1440 > 1 ? "s" : "")"
    }

    static func locationIcon(for type: String) -> String {
        locationTypes.first(where: { $0.0 == type })?.2 ?? "mappin"
    }

    static func locationName(for type: String) -> String {
        locationTypes.first(where: { $0.0 == type })?.1 ?? type
    }

    func save() async {
        guard isValid else {
            error = "Please fill in all required fields."
            return
        }

        isSaving = true
        error = nil

        let builtLocations: [EventTypeLocation]? = locations.isEmpty ? nil : locations.map {
            EventTypeLocation(
                type: $0.type,
                address: $0.type == "inPerson" ? $0.address : nil,
                link: $0.type == "link" ? $0.link : nil,
                displayLocationPublicly: true
            )
        }

        let builtSeats: EventTypeSeats? = seatsEnabled ? EventTypeSeats(
            seatsPerTimeSlot: seatsPerTimeSlot,
            showAttendeeInfo: showAttendeeInfo,
            showAvailabilityCount: showAvailabilityCount
        ) : nil

        let builtRecurrence: EventTypeRecurrence? = recurringEnabled ? EventTypeRecurrence(
            frequency: recurrenceFrequency,
            interval: recurrenceInterval,
            count: recurrenceCount
        ) : nil

        do {
            if let existing = editingEventType {
                let request = UpdateEventTypeRequest(
                    title: title.trimmed,
                    slug: slug.trimmed,
                    lengthInMinutes: lengthInMinutes,
                    description: description.trimmed.isEmpty ? nil : description.trimmed,
                    scheduleId: scheduleId,
                    hidden: hidden,
                    slotInterval: slotInterval,
                    minimumBookingNotice: minimumBookingNotice,
                    beforeEventBuffer: beforeEventBuffer,
                    afterEventBuffer: afterEventBuffer,
                    disableGuests: disableGuests,
                    requiresConfirmation: requiresConfirmation,
                    seats: builtSeats,
                    recurrence: builtRecurrence,
                    locations: builtLocations
                )
                _ = try await service.updateEventType(id: existing.id, request)
            } else {
                let request = CreateEventTypeRequest(
                    title: title.trimmed,
                    slug: slug.trimmed,
                    lengthInMinutes: lengthInMinutes,
                    description: description.trimmed.isEmpty ? nil : description.trimmed,
                    scheduleId: scheduleId,
                    hidden: hidden,
                    locations: builtLocations,
                    slotInterval: slotInterval,
                    minimumBookingNotice: minimumBookingNotice,
                    beforeEventBuffer: beforeEventBuffer,
                    afterEventBuffer: afterEventBuffer,
                    disableGuests: disableGuests,
                    requiresConfirmation: requiresConfirmation,
                    seats: builtSeats,
                    recurrence: builtRecurrence
                )
                _ = try await service.createEventType(request)
            }
            didSaveSuccessfully = true
        } catch {
            self.error = error.localizedDescription
        }

        isSaving = false
    }
}

// MARK: - Editable Location

struct EditableLocation: Identifiable {
    let id = UUID()
    var type: String
    var address: String?
    var link: String?
}
