import SwiftUI

struct ScheduleDetailView: View {
    @EnvironmentObject var services: ServiceContainer
    let schedule: Schedule
    @State private var showEditForm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(schedule.name)
                            .font(.title2.bold())
                        if schedule.isDefault ?? false {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                        }
                        Spacer()
                    }

                    if let tz = schedule.timeZone {
                        Label(tz, systemImage: "globe")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .cardStyle()

                // Availability Grid
                VStack(alignment: .leading, spacing: 12) {
                    Text("Weekly Availability")
                        .font(.headline)

                    if let avail = schedule.availability, !avail.isEmpty {
                        AvailabilityGridView(availability: avail)
                            .frame(height: CGFloat((22 - 6)) * 30)
                    } else {
                        Text("No availability configured")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .cardStyle()

                // Availability Details
                if let avail = schedule.availability, !avail.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Time Slots")
                            .font(.headline)

                        ForEach(Array(avail.enumerated()), id: \.offset) { _, slot in
                            HStack {
                                Text((slot.days ?? []).map { String($0.prefix(3)) }.joined(separator: ", "))
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text("\(slot.startTime ?? "?") – \(slot.endTime ?? "?")")
                                    .font(.subheadline.monospaced())
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .cardStyle()
                }

                // Overrides
                if let overrides = schedule.overrides, !overrides.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Date Overrides")
                            .font(.headline)

                        ForEach(Array(overrides.enumerated()), id: \.offset) { _, override_ in
                            HStack {
                                Text(override_.date ?? "Unknown date")
                                    .font(.subheadline.weight(.medium))
                                Spacer()
                                Text("\(override_.startTime ?? "?") – \(override_.endTime ?? "?")")
                                    .font(.subheadline.monospaced())
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .cardStyle()
                }
            }
            .padding()
        }
        .navigationTitle("Schedule")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showEditForm = true }
            }
        }
        .sheet(isPresented: $showEditForm) {
            NavigationStack {
                ScheduleFormView(schedule: schedule)
                    .environmentObject(services)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ScheduleDetailView(schedule: Schedule(
            id: 1, ownerId: 1, name: "Working Hours",
            timeZone: "America/New_York",
            availability: [
                AvailabilitySlot(days: ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday"], startTime: "09:00", endTime: "17:00"),
                AvailabilitySlot(days: ["Saturday"], startTime: "10:00", endTime: "14:00")
            ],
            isDefault: true, overrides: nil
        ))
        .environmentObject(ServiceContainer(authService: AuthenticationService()))
    }
}
