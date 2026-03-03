import SwiftUI

struct BookingsListView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var viewModel: BookingsViewModelWrapper = BookingsViewModelWrapper()

    var body: some View {
        NavigationStack {
            Group {
                if let vm = viewModel.vm {
                    bookingsContent(vm: vm)
                } else {
                    LoadingView()
                }
            }
            .navigationTitle("Bookings")
        }
        .onAppear {
            if viewModel.vm == nil {
                let vm = BookingsViewModel(service: services.bookingsService)
                viewModel.vm = vm
                Task { await vm.loadBookings() }
            }
        }
    }

    @ViewBuilder
    private func bookingsContent(vm: BookingsViewModel) -> some View {
        VStack(spacing: 0) {
            // Filter picker
            Picker("Filter", selection: Binding(
                get: { vm.selectedFilter },
                set: { newValue in
                    vm.selectedFilter = newValue
                    Task { await vm.loadBookings() }
                }
            )) {
                ForEach(BookingsViewModel.Filter.allCases) { filter in
                    Text(filter.displayName).tag(filter)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)

            // Search
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("Search bookings...", text: Binding(
                    get: { vm.searchText },
                    set: { vm.searchText = $0 }
                ))
            }
            .padding(10)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .padding(.horizontal)
            .padding(.bottom, 8)

            // Content
            if vm.isLoading && vm.bookings.isEmpty {
                LoadingView()
            } else if let error = vm.error, vm.bookings.isEmpty {
                ErrorView(error: error) { await vm.loadBookings() }
            } else if vm.filteredBookings.isEmpty {
                EmptyStateView(
                    icon: "calendar.badge.exclamationmark",
                    title: "No Bookings",
                    message: "No \(vm.selectedFilter.displayName.lowercased()) bookings found."
                )
            } else {
                List(vm.filteredBookings) { booking in
                    NavigationLink(value: booking) {
                        BookingRowView(booking: booking)
                    }
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                }
                .listStyle(.plain)
            }
        }
        .navigationDestination(for: Booking.self) { booking in
            BookingDetailView(booking: booking)
                .environmentObject(services)
        }
        .refreshable {
            await vm.refresh()
        }
    }
}

@MainActor
private final class BookingsViewModelWrapper: ObservableObject {
    @Published var vm: BookingsViewModel?
}

#Preview {
    BookingsListView()
        .environmentObject(ServiceContainer(authService: AuthenticationService()))
}
