import SwiftUI

struct ScheduleRowView: View {
    let schedule: Schedule

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(schedule.name)
                        .font(.body.weight(.medium))

                    if schedule.isDefault ?? false {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.yellow)
                    }
                }

                Text(schedule.availabilitySummary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            if let tz = schedule.timeZone {
                Text(tz.components(separatedBy: "/").last?.replacingOccurrences(of: "_", with: " ") ?? tz)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 3)
                    .background(Color(.systemGray5))
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        ScheduleRowView(schedule: Schedule(
            id: 1, ownerId: 1, name: "Working Hours",
            timeZone: "America/New_York",
            availability: [AvailabilitySlot(days: ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"], startTime: "09:00", endTime: "17:00")],
            isDefault: true, overrides: nil
        ))
        ScheduleRowView(schedule: Schedule(
            id: 2, ownerId: 1, name: "Weekend",
            timeZone: "America/New_York",
            availability: [AvailabilitySlot(days: ["Saturday"], startTime: "10:00", endTime: "14:00")],
            isDefault: false, overrides: nil
        ))
    }
}
