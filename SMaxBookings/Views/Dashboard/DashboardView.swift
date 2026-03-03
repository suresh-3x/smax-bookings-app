import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var viewModel: DashboardViewModel

    init() {
        _viewModel = StateObject(wrappedValue: DashboardViewModel(
            bookingsService: BookingsService(client: CalAPIClient(authService: AuthenticationService())),
            eventTypesService: EventTypesService(client: CalAPIClient(authService: AuthenticationService())),
            userService: UserService(client: CalAPIClient(authService: AuthenticationService()))
        ))
    }

    var body: some View {
        DashboardContentView()
    }
}

struct DashboardContentView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var viewModel: DashboardViewModelWrapper

    init() {
        _viewModel = StateObject(wrappedValue: DashboardViewModelWrapper())
    }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.vm == nil {
                    LoadingView(message: "Loading dashboard...")
                } else if let vm = viewModel.vm {
                    dashboardContent(vm: vm)
                }
            }
            .navigationTitle("Dashboard")
        }
        .onAppear {
            if viewModel.vm == nil {
                viewModel.vm = DashboardViewModel(
                    bookingsService: services.bookingsService,
                    eventTypesService: services.eventTypesService,
                    userService: services.userService
                )
                Task { await viewModel.vm?.loadDashboard() }
            }
        }
    }

    @ViewBuilder
    private func dashboardContent(vm: DashboardViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Greeting
                Text(vm.greeting)
                    .font(.title2.bold())
                    .padding(.horizontal)

                // Stats cards
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        StatCard(
                            title: "Today",
                            value: "\(vm.todayBookingsCount)",
                            icon: "calendar.badge.clock",
                            color: .blue
                        )
                        StatCard(
                            title: "Upcoming",
                            value: "\(vm.upcomingBookings.count)",
                            icon: "arrow.forward.circle",
                            color: .green
                        )
                        StatCard(
                            title: "Pending",
                            value: "\(vm.unconfirmedCount)",
                            icon: "exclamationmark.circle",
                            color: .orange
                        )
                        StatCard(
                            title: "Event Types",
                            value: "\(vm.eventTypesCount)",
                            icon: "list.bullet.rectangle",
                            color: .purple
                        )
                    }
                    .padding(.horizontal)
                }

                // Upcoming Bookings
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Upcoming Bookings")
                            .font(.headline)
                        Spacer()
                    }
                    .padding(.horizontal)

                    if vm.upcomingBookings.isEmpty {
                        VStack(spacing: 8) {
                            Image(systemName: "calendar")
                                .font(.title)
                                .foregroundStyle(.secondary)
                            Text("No upcoming bookings")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                    } else {
                        ForEach(vm.upcomingBookings) { booking in
                            NavigationLink(value: booking) {
                                BookingRowView(booking: booking)
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal)
                        }
                    }
                }

                if let error = vm.error {
                    ErrorView(message: error.localizedDescription) {
                        await vm.loadDashboard()
                    }
                }
            }
            .padding(.vertical)
        }
        .refreshable {
            await vm.loadDashboard()
        }
        .navigationDestination(for: Booking.self) { booking in
            BookingDetailView(booking: booking)
                .environmentObject(services)
        }
    }
}

// Wrapper to handle deferred initialization
@MainActor
final class DashboardViewModelWrapper: ObservableObject {
    @Published var vm: DashboardViewModel?
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)

            Text(value)
                .font(.title.bold())

            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .statCardStyle()
    }
}

#Preview {
    DashboardContentView()
        .environmentObject(ServiceContainer(authService: AuthenticationService()))
}
