import SwiftUI

struct AvailabilityGridView: View {
    let availability: [AvailabilitySlot]

    private let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    private let daysFull = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
    private let startHour = 6
    private let endHour = 22
    private let hourHeight: CGFloat = 30

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header row
            HStack(spacing: 0) {
                Text("")
                    .frame(width: 40)
                ForEach(days, id: \.self) { day in
                    Text(day)
                        .font(.caption2.weight(.medium))
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.bottom, 4)

            // Time grid
            ZStack(alignment: .topLeading) {
                // Background lines
                VStack(spacing: 0) {
                    ForEach(startHour..<endHour, id: \.self) { hour in
                        HStack(spacing: 0) {
                            Text("\(hour):00")
                                .font(.system(size: 8))
                                .foregroundStyle(.tertiary)
                                .frame(width: 40, alignment: .trailing)
                                .padding(.trailing, 4)

                            Rectangle()
                                .fill(Color(.systemGray5))
                                .frame(height: 1)
                        }
                        .frame(height: hourHeight)
                    }
                }

                // Availability blocks
                HStack(spacing: 2) {
                    Spacer()
                        .frame(width: 44)

                    ForEach(0..<7, id: \.self) { dayIndex in
                        GeometryReader { geo in
                            let dayName = daysFull[dayIndex]
                            let slots = slotsForDay(dayName)
                            ForEach(Array(slots.enumerated()), id: \.offset) { _, slot in
                                if let start = timeToOffset(slot.startTime ?? "09:00"),
                                   let end = timeToOffset(slot.endTime ?? "17:00") {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color.calPrimary.opacity(0.3))
                                        .frame(height: max(0, end - start))
                                        .offset(y: start)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
        }
    }

    private func slotsForDay(_ day: String) -> [AvailabilitySlot] {
        availability.filter { ($0.days ?? []).contains(day) }
    }

    private func timeToOffset(_ timeString: String) -> CGFloat? {
        let parts = timeString.split(separator: ":").compactMap { Int($0) }
        guard parts.count >= 2 else { return nil }
        let hour = parts[0]
        let minute = parts[1]
        let totalMinutes = (hour - startHour) * 60 + minute
        return CGFloat(totalMinutes) / 60.0 * hourHeight
    }
}

#Preview {
    AvailabilityGridView(availability: [
        AvailabilitySlot(days: ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"], startTime: "09:00", endTime: "17:00"),
        AvailabilitySlot(days: ["Saturday"], startTime: "10:00", endTime: "14:00")
    ])
    .padding()
}
