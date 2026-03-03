import SwiftUI

struct SchedulesListView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var wrapper = SchedulesViewModelWrapper()

    var body: some View {
        NavigationStack {
            Group {
                if let vm = wrapper.vm {
                    schedulesContent(vm: vm)
                } else {
                    LoadingView()
                }
            }
            .navigationTitle("Availability")
        }
        .onAppear {
            if wrapper.vm == nil {
                let vm = SchedulesViewModel(service: services.schedulesService)
                wrapper.vm = vm
                Task { await vm.loadSchedules() }
            }
        }
    }

    @ViewBuilder
    private func schedulesContent(vm: SchedulesViewModel) -> some View {
        Group {
            if vm.isLoading && vm.schedules.isEmpty {
                LoadingView()
            } else if let error = vm.error, vm.schedules.isEmpty {
                ErrorView(error: error) { await vm.loadSchedules() }
            } else if vm.schedules.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "No Schedules",
                    message: "Create a schedule to set your availability."
                )
            } else {
                List {
                    ForEach(vm.schedules) { schedule in
                        NavigationLink(value: schedule) {
                            ScheduleRowView(schedule: schedule)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let schedule = vm.schedules[index]
                            Task { await vm.deleteSchedule(schedule) }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                NavigationLink(value: "create") {
                    Image(systemName: "plus")
                }
            }
        }
        .navigationDestination(for: Schedule.self) { schedule in
            ScheduleDetailView(schedule: schedule)
                .environmentObject(services)
        }
        .navigationDestination(for: String.self) { value in
            if value == "create" {
                ScheduleFormView(schedule: nil)
                    .environmentObject(services)
            }
        }
        .refreshable {
            await vm.refresh()
        }
    }
}

@MainActor
private final class SchedulesViewModelWrapper: ObservableObject {
    @Published var vm: SchedulesViewModel?
}

#Preview {
    SchedulesListView()
        .environmentObject(ServiceContainer(authService: AuthenticationService()))
}
