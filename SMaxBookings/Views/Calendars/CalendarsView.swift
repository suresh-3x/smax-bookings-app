import SwiftUI

struct CalendarsView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var wrapper = CalendarsViewModelWrapper()

    var body: some View {
        Group {
            if let vm = wrapper.vm {
                calendarsContent(vm: vm)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Calendars")
        .onAppear {
            if wrapper.vm == nil {
                let vm = CalendarsViewModel(service: services.calendarsService)
                wrapper.vm = vm
                Task { await vm.loadCalendars() }
            }
        }
    }

    @ViewBuilder
    private func calendarsContent(vm: CalendarsViewModel) -> some View {
        Group {
            if vm.isLoading && vm.connectedCalendars.isEmpty {
                LoadingView()
            } else if let error = vm.error, vm.connectedCalendars.isEmpty {
                ErrorView(error: error) { await vm.loadCalendars() }
            } else if vm.connectedCalendars.isEmpty {
                EmptyStateView(
                    icon: "calendar.badge.plus",
                    title: "No Calendars Connected",
                    message: "Connect your calendars in the Cal.com web app to sync availability and bookings."
                )
            } else {
                List {
                    Section {
                        HStack {
                            Label("Connected", systemImage: "link")
                            Spacer()
                            Text("\(vm.connectedCalendars.count)")
                                .foregroundStyle(.secondary)
                        }
                        HStack {
                            Label("Total Calendars", systemImage: "calendar")
                            Spacer()
                            Text("\(vm.totalCalendarsCount)")
                                .foregroundStyle(.secondary)
                        }
                        HStack {
                            Label("Syncing", systemImage: "arrow.triangle.2.circlepath")
                            Spacer()
                            Text("\(vm.selectedCalendarsCount)")
                                .foregroundStyle(.secondary)
                        }
                    } header: {
                        Text("Overview")
                    }

                    ForEach(vm.connectedCalendars) { connection in
                        Section(connection.integrationName) {
                            if let calendars = connection.calendars, !calendars.isEmpty {
                                ForEach(calendars) { calendar in
                                    HStack(spacing: 12) {
                                        Image(systemName: calendar.isSelected ?? false ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(calendar.isSelected ?? false ? .green : .gray)

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(calendar.displayName)
                                                .font(.subheadline)
                                            if calendar.readOnly ?? false {
                                                Text("Read only")
                                                    .font(.caption2)
                                                    .foregroundStyle(.orange)
                                            }
                                        }
                                    }
                                }
                            } else {
                                Text("No calendars found")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .refreshable {
            await vm.refresh()
        }
    }
}

@MainActor
private final class CalendarsViewModelWrapper: ObservableObject {
    @Published var vm: CalendarsViewModel?
}
