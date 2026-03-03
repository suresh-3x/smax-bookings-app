import SwiftUI

struct EventTypeDetailView: View {
    @EnvironmentObject var services: ServiceContainer
    let eventType: EventType
    @State private var showEditForm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(eventType.title)
                            .font(.title2.bold())
                        Spacer()
                        Image(systemName: eventType.isVisible ? "eye" : "eye.slash")
                            .foregroundStyle(eventType.isVisible ? .green : .secondary)
                    }

                    Text("/\(eventType.slug)")
                        .font(.subheadline.monospaced())
                        .foregroundStyle(.secondary)
                }
                .cardStyle()

                // Duration & Timing
                VStack(alignment: .leading, spacing: 12) {
                    Text("Timing")
                        .font(.headline)

                    DetailRow(icon: "clock", label: "Duration", value: eventType.durationText)

                    if let slotInterval = eventType.slotInterval {
                        DetailRow(icon: "clock.arrow.circlepath", label: "Slot Interval", value: "\(slotInterval) min")
                    }
                    if let notice = eventType.minimumBookingNotice {
                        DetailRow(icon: "bell", label: "Min Booking Notice", value: "\(notice) min")
                    }
                    if let before = eventType.beforeEventBuffer, before > 0 {
                        DetailRow(icon: "arrow.left", label: "Buffer Before", value: "\(before) min")
                    }
                    if let after = eventType.afterEventBuffer, after > 0 {
                        DetailRow(icon: "arrow.right", label: "Buffer After", value: "\(after) min")
                    }
                }
                .cardStyle()

                // Description
                if let desc = eventType.description, !desc.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.headline)
                        Text(desc)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .cardStyle()
                }

                // Locations
                if let locations = eventType.locations, !locations.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Locations")
                            .font(.headline)
                        ForEach(Array(locations.enumerated()), id: \.offset) { _, location in
                            HStack {
                                Image(systemName: "mappin")
                                    .foregroundStyle(.secondary)
                                Text(location.type ?? "Unknown")
                                    .font(.subheadline)
                                if let addr = location.address {
                                    Text("(\(addr))")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .cardStyle()
                }

                // Options
                VStack(alignment: .leading, spacing: 12) {
                    Text("Options")
                        .font(.headline)

                    if let disableGuests = eventType.disableGuests {
                        DetailRow(icon: "person.2", label: "Guests", value: disableGuests ? "Disabled" : "Allowed")
                    }
                    if let requiresConfirmation = eventType.requiresConfirmation {
                        DetailRow(icon: "checkmark.circle", label: "Requires Confirmation", value: requiresConfirmation ? "Yes" : "No")
                    }
                    if let price = eventType.price, price > 0 {
                        DetailRow(icon: "dollarsign.circle", label: "Price", value: "\(eventType.currency ?? "$")\(String(format: "%.2f", price))")
                    }
                }
                .cardStyle()

                // Booking URL
                if let bookingUrl = eventType.bookingUrl, !bookingUrl.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Booking URL")
                            .font(.headline)
                        HStack {
                            Text(bookingUrl)
                                .font(.caption.monospaced())
                                .foregroundStyle(.blue)
                                .lineLimit(1)
                            Spacer()
                            Button {
                                UIPasteboard.general.string = bookingUrl
                            } label: {
                                Image(systemName: "doc.on.doc")
                            }
                        }
                    }
                    .cardStyle()
                }
            }
            .padding()
        }
        .navigationTitle("Event Type")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showEditForm = true
                } label: {
                    Text("Edit")
                }
            }
        }
        .sheet(isPresented: $showEditForm) {
            NavigationStack {
                EventTypeFormView(eventType: eventType)
                    .environmentObject(services)
            }
        }
    }
}

struct DetailRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack {
            Label(label, systemImage: icon)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.medium))
        }
    }
}

#Preview {
    NavigationStack {
        EventTypeDetailView(eventType: EventType(
            id: 1, title: "Design Review", slug: "design-review",
            description: "Weekly design review with the product team",
            lengthInMinutes: 60, locations: nil,
            bookingUrl: "https://cal.example.com/user/design-review",
            hidden: false, scheduleId: 1, ownerId: 1,
            price: nil, currency: nil, minimumBookingNotice: 120,
            beforeEventBuffer: 10, afterEventBuffer: 10, slotInterval: 15,
            disableGuests: false, requiresConfirmation: true, color: nil,
            seats: nil, recurrence: nil, users: nil
        ))
        .environmentObject(ServiceContainer(authService: AuthenticationService()))
    }
}
