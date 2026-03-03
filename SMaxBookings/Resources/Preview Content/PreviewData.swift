import Foundation

enum PreviewData {
    static let user = User(
        id: 1,
        username: "johndoe",
        email: "john@example.com",
        name: "John Doe",
        avatarUrl: nil,
        bio: "Software Engineer",
        timeFormat: 12,
        defaultScheduleId: 1,
        weekStart: "Monday",
        timeZone: "America/New_York",
        organizationId: nil,
        organization: nil
    )

    static let bookingAccepted = Booking(
        id: 1, uid: "booking-001", title: "Design Review",
        description: "Weekly design review meeting with the product team",
        status: .accepted,
        start: "2026-03-01T10:00:00Z", end: "2026-03-01T10:30:00Z",
        duration: 30, hosts: nil,
        attendees: [
            BookingAttendee(name: "John Doe", email: "john@example.com", timeZone: "America/New_York", language: "en", absent: nil),
            BookingAttendee(name: "Jane Smith", email: "jane@example.com", timeZone: "Europe/London", language: "en", absent: nil)
        ],
        location: "Google Meet",
        createdAt: "2026-02-25T12:00:00Z", updatedAt: nil,
        cancellationReason: nil, reschedulingReason: nil,
        eventType: BookingEventType(id: 1, slug: "design-review", title: "Design Review"),
        rating: nil, absentHost: nil,
        meetingUrl: "https://meet.google.com/abc-def-ghi"
    )

    static let bookingPending = Booking(
        id: 2, uid: "booking-002", title: "Team Standup",
        description: nil,
        status: .pending,
        start: "2026-03-02T09:00:00Z", end: "2026-03-02T09:15:00Z",
        duration: 15, hosts: nil,
        attendees: [
            BookingAttendee(name: "Alice Johnson", email: "alice@example.com", timeZone: "America/Chicago", language: "en", absent: nil)
        ],
        location: nil,
        createdAt: "2026-02-26T08:00:00Z", updatedAt: nil,
        cancellationReason: nil, reschedulingReason: nil,
        eventType: BookingEventType(id: 2, slug: "standup", title: "Standup"),
        rating: nil, absentHost: nil,
        meetingUrl: nil
    )

    static let eventType = EventType(
        id: 1, title: "Quick Chat", slug: "quick-chat",
        description: "A quick 15-minute chat for introductions",
        lengthInMinutes: 15,
        locations: [EventTypeLocation(type: "integrations:google:meet", address: nil, link: nil, displayLocationPublicly: true)],
        bookingUrl: "https://cal.example.com/johndoe/quick-chat",
        hidden: false, scheduleId: 1, ownerId: 1,
        price: nil, currency: nil, minimumBookingNotice: 60,
        beforeEventBuffer: 5, afterEventBuffer: 5, slotInterval: 15,
        disableGuests: false, requiresConfirmation: false, color: nil,
        seats: nil, recurrence: nil, users: nil
    )

    static let schedule = Schedule(
        id: 1, ownerId: 1, name: "Working Hours",
        timeZone: "America/New_York",
        availability: [
            AvailabilitySlot(days: ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"], startTime: "09:00", endTime: "17:00")
        ],
        isDefault: true,
        overrides: nil
    )

    static let team = Team(
        id: 1, name: "Engineering", slug: "engineering",
        bio: "Building great products", logoUrl: nil,
        members: [
            TeamMember(id: 1, name: "John Doe", email: "john@example.com", role: "OWNER", avatarUrl: nil, accepted: true),
            TeamMember(id: 2, name: "Jane Smith", email: "jane@example.com", role: "MEMBER", avatarUrl: nil, accepted: true)
        ],
        isOrganization: false, parentId: nil
    )
}
