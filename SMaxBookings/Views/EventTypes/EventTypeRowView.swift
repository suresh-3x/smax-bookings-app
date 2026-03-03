import SwiftUI

struct EventTypeRowView: View {
    let eventType: EventType

    var body: some View {
        HStack(spacing: 12) {
            // Visibility indicator
            Image(systemName: eventType.isVisible ? "eye" : "eye.slash")
                .foregroundStyle(eventType.isVisible ? .green : .secondary)
                .font(.caption)

            VStack(alignment: .leading, spacing: 4) {
                Text(eventType.title)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                Text("/\(eventType.slug)")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Text(eventType.durationText)
                .font(.caption.weight(.medium))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.calPrimary.opacity(0.1))
                .clipShape(Capsule())
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        EventTypeRowView(eventType: EventType(
            id: 1, title: "Quick Chat", slug: "quick-chat",
            description: nil, lengthInMinutes: 15, locations: nil,
            bookingUrl: nil, hidden: false, scheduleId: nil, ownerId: nil,
            price: nil, currency: nil, minimumBookingNotice: nil,
            beforeEventBuffer: nil, afterEventBuffer: nil, slotInterval: nil,
            disableGuests: nil, requiresConfirmation: nil, color: nil,
            seats: nil, recurrence: nil, users: nil
        ))
        EventTypeRowView(eventType: EventType(
            id: 2, title: "Design Review", slug: "design-review",
            description: nil, lengthInMinutes: 60, locations: nil,
            bookingUrl: nil, hidden: true, scheduleId: nil, ownerId: nil,
            price: nil, currency: nil, minimumBookingNotice: nil,
            beforeEventBuffer: nil, afterEventBuffer: nil, slotInterval: nil,
            disableGuests: nil, requiresConfirmation: nil, color: nil,
            seats: nil, recurrence: nil, users: nil
        ))
    }
}
