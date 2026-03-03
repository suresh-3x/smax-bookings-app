import SwiftUI

struct BookingRowView: View {
    let booking: Booking

    var body: some View {
        HStack(spacing: 12) {
            // Status indicator
            Circle()
                .fill(Color.forBookingStatus(booking.status))
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 4) {
                Text(booking.title)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                Text(booking.attendeeNames)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(booking.start.friendlyDate)
                    .font(.caption.weight(.medium))

                Text(booking.start.formattedAsTime)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if booking.durationMinutes > 0 {
                    Text("\(booking.durationMinutes) min")
                        .font(.caption2)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.calPrimary.opacity(0.1))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

#Preview {
    VStack {
        BookingRowView(booking: Booking(
            id: 1, uid: "abc-123", title: "Design Review",
            description: nil, status: .accepted,
            start: "2026-03-01T10:00:00Z", end: "2026-03-01T10:30:00Z",
            duration: 30, hosts: nil,
            attendees: [BookingAttendee(name: "John Doe", email: "john@example.com", timeZone: nil, language: nil, absent: nil)],
            location: nil, createdAt: nil, updatedAt: nil,
            cancellationReason: nil, reschedulingReason: nil,
            eventType: nil, rating: nil, absentHost: nil, meetingUrl: nil
        ))
        BookingRowView(booking: Booking(
            id: 2, uid: "def-456", title: "Team Standup",
            description: nil, status: .pending,
            start: "2026-03-02T09:00:00Z", end: "2026-03-02T09:15:00Z",
            duration: 15, hosts: nil,
            attendees: [BookingAttendee(name: "Jane Smith", email: "jane@example.com", timeZone: nil, language: nil, absent: nil)],
            location: nil, createdAt: nil, updatedAt: nil,
            cancellationReason: nil, reschedulingReason: nil,
            eventType: nil, rating: nil, absentHost: nil, meetingUrl: nil
        ))
    }
    .padding()
}
