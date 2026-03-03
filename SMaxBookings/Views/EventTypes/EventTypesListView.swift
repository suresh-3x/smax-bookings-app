import SwiftUI

struct EventTypesListView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var wrapper = EventTypesViewModelWrapper()

    var body: some View {
        NavigationStack {
            Group {
                if let vm = wrapper.vm {
                    eventTypesContent(vm: vm)
                } else {
                    LoadingView()
                }
            }
            .navigationTitle("Event Types")
        }
        .onAppear {
            if wrapper.vm == nil {
                let vm = EventTypesViewModel(service: services.eventTypesService)
                wrapper.vm = vm
                Task { await vm.loadEventTypes() }
            }
        }
    }

    @ViewBuilder
    private func eventTypesContent(vm: EventTypesViewModel) -> some View {
        Group {
            if vm.isLoading && vm.eventTypes.isEmpty {
                LoadingView()
            } else if let error = vm.error, vm.eventTypes.isEmpty {
                ErrorView(error: error) { await vm.loadEventTypes() }
            } else if vm.eventTypes.isEmpty {
                EmptyStateView(
                    icon: "list.bullet.rectangle",
                    title: "No Event Types",
                    message: "Create your first event type to start accepting bookings."
                )
            } else {
                List {
                    ForEach(vm.eventTypes) { eventType in
                        NavigationLink(value: eventType) {
                            EventTypeRowView(eventType: eventType)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let eventType = vm.eventTypes[index]
                            Task { await vm.deleteEventType(eventType) }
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
        .navigationDestination(for: EventType.self) { eventType in
            EventTypeDetailView(eventType: eventType)
                .environmentObject(services)
        }
        .navigationDestination(for: String.self) { value in
            if value == "create" {
                EventTypeFormView(eventType: nil)
                    .environmentObject(services)
            }
        }
        .refreshable {
            await vm.refresh()
        }
    }
}

@MainActor
private final class EventTypesViewModelWrapper: ObservableObject {
    @Published var vm: EventTypesViewModel?
}

#Preview {
    EventTypesListView()
        .environmentObject(ServiceContainer(authService: AuthenticationService()))
}
