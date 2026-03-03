import SwiftUI

struct BookingDetailView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var viewModel: BookingDetailViewModelWrapper

    let booking: Booking

    init(booking: Booking) {
        self.booking = booking
        _viewModel = StateObject(wrappedValue: BookingDetailViewModelWrapper())
    }

    var body: some View {
        Group {
            if let vm = viewModel.vm {
                detailContent(vm: vm)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Booking Details")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if viewModel.vm == nil {
                viewModel.vm = BookingDetailViewModel(booking: booking, service: services.bookingsService)
            }
        }
    }

    @ViewBuilder
    private func detailContent(vm: BookingDetailViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(vm.booking.title)
                            .font(.title2.bold())
                        Spacer()
                        StatusBadgeView(status: vm.booking.status)
                    }

                    Label(vm.booking.formattedDateRange, systemImage: "calendar")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    if vm.booking.durationMinutes > 0 {
                        Label("\(vm.booking.durationMinutes) minutes", systemImage: "clock")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .cardStyle()

                // Location
                if let location = vm.booking.location, !location.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Location")
                            .font(.headline)
                        Label(location, systemImage: "mappin.and.ellipse")
                            .font(.subheadline)
                    }
                    .cardStyle()
                }

                // Meeting URL
                if let url = vm.booking.meetingUrl, !url.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Meeting Link")
                            .font(.headline)
                        Link(destination: URL(string: url) ?? URL(string: "https://example.com")!) {
                            Label("Join Meeting", systemImage: "video")
                                .font(.subheadline)
                        }
                    }
                    .cardStyle()
                }

                // Attendees
                VStack(alignment: .leading, spacing: 8) {
                    Text("Attendees")
                        .font(.headline)

                    if let attendees = vm.booking.attendees, !attendees.isEmpty {
                        ForEach(attendees) { attendee in
                            HStack {
                                Image(systemName: "person.circle.fill")
                                    .foregroundStyle(.secondary)
                                    .font(.title3)
                                VStack(alignment: .leading) {
                                    Text(attendee.name)
                                        .font(.subheadline.weight(.medium))
                                    Text(attendee.email)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if let tz = attendee.timeZone {
                                    Text(tz.components(separatedBy: "/").last ?? tz)
                                        .font(.caption2)
                                        .foregroundStyle(.tertiary)
                                }
                            }
                            .padding(.vertical, 2)
                        }
                    } else {
                        Text("No attendees")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .cardStyle()

                // Description
                if let desc = vm.booking.description, !desc.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Description")
                            .font(.headline)
                        Text(desc)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .cardStyle()
                }

                // Event Type
                if let eventType = vm.booking.eventType {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Event Type")
                            .font(.headline)
                        if let title = eventType.title {
                            Label(title, systemImage: "list.bullet.rectangle")
                                .font(.subheadline)
                        }
                        if let slug = eventType.slug {
                            Text("/\(slug)")
                                .font(.caption.monospaced())
                                .foregroundStyle(.secondary)
                        }
                    }
                    .cardStyle()
                }

                // Error display
                if let error = vm.actionError {
                    Text(error)
                        .font(.callout)
                        .foregroundStyle(.red)
                        .padding()
                }

                // Action Buttons
                if vm.canConfirm || vm.canDecline || vm.canCancel || vm.canReschedule {
                    VStack(spacing: 12) {
                        if vm.canConfirm {
                            Button {
                                Task { await vm.confirmBooking() }
                            } label: {
                                Label("Confirm Booking", systemImage: "checkmark.circle")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.borderedProminent)
                            .tint(.green)
                            .disabled(vm.isPerformingAction)
                        }

                        if vm.canReschedule {
                            Button {
                                vm.showRescheduleSheet = true
                            } label: {
                                Label("Reschedule", systemImage: "arrow.triangle.2.circlepath")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .tint(.blue)
                        }

                        if vm.canDecline {
                            Button {
                                vm.showDeclineSheet = true
                            } label: {
                                Label("Decline", systemImage: "xmark.circle")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                            .tint(.orange)
                        }

                        if vm.canCancel {
                            Button(role: .destructive) {
                                vm.showCancelConfirmation = true
                            } label: {
                                Label("Cancel Booking", systemImage: "trash")
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.bordered)
                        }
                    }
                    .padding()
                    .disabled(vm.isPerformingAction)
                }

                if vm.isPerformingAction {
                    HStack {
                        Spacer()
                        ProgressView("Processing...")
                        Spacer()
                    }
                }
            }
            .padding()
        }
        // Cancel confirmation
        .alert("Cancel Booking", isPresented: Binding(
            get: { vm.showCancelConfirmation },
            set: { vm.showCancelConfirmation = $0 }
        )) {
            TextField("Reason (optional)", text: Binding(
                get: { vm.cancellationReason },
                set: { vm.cancellationReason = $0 }
            ))
            Button("Cancel Booking", role: .destructive) {
                Task { await vm.cancelBooking() }
            }
            Button("Keep", role: .cancel) {}
        } message: {
            Text("Are you sure you want to cancel this booking?")
        }
        // Decline sheet
        .sheet(isPresented: Binding(
            get: { vm.showDeclineSheet },
            set: { vm.showDeclineSheet = $0 }
        )) {
            NavigationStack {
                Form {
                    Section("Reason for declining") {
                        TextEditor(text: Binding(
                            get: { vm.declineReason },
                            set: { vm.declineReason = $0 }
                        ))
                        .frame(minHeight: 100)
                    }
                }
                .navigationTitle("Decline Booking")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { vm.showDeclineSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Decline") {
                            Task {
                                await vm.declineBooking()
                                vm.showDeclineSheet = false
                            }
                        }
                        .disabled(vm.declineReason.trimmed.isEmpty)
                    }
                }
            }
            .presentationDetents([.medium])
        }
        // Reschedule sheet
        .sheet(isPresented: Binding(
            get: { vm.showRescheduleSheet },
            set: { vm.showRescheduleSheet = $0 }
        )) {
            NavigationStack {
                Form {
                    DatePicker("New Date & Time",
                               selection: Binding(
                                get: { vm.rescheduleDate },
                                set: { vm.rescheduleDate = $0 }
                               ),
                               in: Date()...,
                               displayedComponents: [.date, .hourAndMinute])
                }
                .navigationTitle("Reschedule")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { vm.showRescheduleSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Reschedule") {
                            Task {
                                await vm.rescheduleBooking()
                                vm.showRescheduleSheet = false
                            }
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }
}

@MainActor
private final class BookingDetailViewModelWrapper: ObservableObject {
    @Published var vm: BookingDetailViewModel?
}

#Preview {
    NavigationStack {
        BookingDetailView(booking: Booking(
            id: 1, uid: "abc-123", title: "Design Review",
            description: "Weekly design review meeting with the team",
            status: .pending,
            start: "2026-03-01T10:00:00Z", end: "2026-03-01T10:30:00Z",
            duration: 30, hosts: nil,
            attendees: [
                BookingAttendee(name: "John Doe", email: "john@example.com", timeZone: "America/New_York", language: nil, absent: nil),
                BookingAttendee(name: "Jane Smith", email: "jane@example.com", timeZone: "Europe/London", language: nil, absent: nil)
            ],
            location: "Google Meet", createdAt: "2026-02-25T12:00:00Z", updatedAt: nil,
            cancellationReason: nil, reschedulingReason: nil,
            eventType: BookingEventType(id: 1, slug: "design-review", title: "Design Review"),
            rating: nil, absentHost: nil, meetingUrl: "https://meet.google.com/abc-def-ghi"
        ))
        .environmentObject(ServiceContainer(authService: AuthenticationService()))
    }
}
