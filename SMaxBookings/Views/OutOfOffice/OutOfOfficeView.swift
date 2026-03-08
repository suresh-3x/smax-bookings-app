import SwiftUI

struct OutOfOfficeView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var wrapper = OOOViewModelWrapper()

    var body: some View {
        Group {
            if let vm = wrapper.vm {
                oooContent(vm: vm)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Out of Office")
        .onAppear {
            if wrapper.vm == nil {
                let vm = OutOfOfficeViewModel(service: services.outOfOfficeService)
                wrapper.vm = vm
                Task { await vm.loadEntries() }
            }
        }
    }

    @ViewBuilder
    private func oooContent(vm: OutOfOfficeViewModel) -> some View {
        Group {
            if vm.isLoading && vm.entries.isEmpty {
                LoadingView()
            } else if let error = vm.error, vm.entries.isEmpty {
                ErrorView(error: error) { await vm.loadEntries() }
            } else if vm.entries.isEmpty {
                EmptyStateView(
                    icon: "sun.horizon",
                    title: "No Time Off Scheduled",
                    message: "Schedule time off to automatically decline new bookings during your absence."
                )
            } else {
                List {
                    if !vm.activeEntries.isEmpty {
                        Section("Currently Active") {
                            ForEach(vm.activeEntries) { entry in
                                OOOEntryRow(entry: entry)
                            }
                            .onDelete { indexSet in
                                for index in indexSet {
                                    let entry = vm.activeEntries[index]
                                    Task { await vm.deleteEntry(entry) }
                                }
                            }
                        }
                    }

                    if !vm.futureEntries.isEmpty {
                        Section("Upcoming") {
                            ForEach(vm.futureEntries) { entry in
                                OOOEntryRow(entry: entry)
                            }
                            .onDelete { indexSet in
                                for index in indexSet {
                                    let entry = vm.futureEntries[index]
                                    Task { await vm.deleteEntry(entry) }
                                }
                            }
                        }
                    }

                    if !vm.pastEntries.isEmpty {
                        Section("Past") {
                            ForEach(vm.pastEntries) { entry in
                                OOOEntryRow(entry: entry)
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    vm.showCreateSheet = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: Binding(get: { vm.showCreateSheet }, set: { vm.showCreateSheet = $0 })) {
            NavigationStack {
                Form {
                    Section("Time Off Period") {
                        DatePicker("Start", selection: Binding(get: { vm.newStartDate }, set: { vm.newStartDate = $0 }),
                                   displayedComponents: [.date])
                        DatePicker("End", selection: Binding(get: { vm.newEndDate }, set: { vm.newEndDate = $0 }),
                                   in: vm.newStartDate...,
                                   displayedComponents: [.date])
                    }

                    Section("Notes (Optional)") {
                        TextEditor(text: Binding(get: { vm.newNotes }, set: { vm.newNotes = $0 }))
                            .frame(minHeight: 80)
                    }

                    if let error = vm.createError {
                        Section {
                            Label(error, systemImage: "exclamationmark.triangle")
                                .foregroundStyle(.red)
                        }
                    }
                }
                .navigationTitle("Schedule Time Off")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { vm.showCreateSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            Task { await vm.createEntry() }
                        }
                        .disabled(vm.isCreating)
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .refreshable {
            await vm.refresh()
        }
    }
}

struct OOOEntryRow: View {
    let entry: OutOfOfficeEntry

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.dateRangeText)
                    .font(.subheadline.weight(.medium))

                if let reason = entry.reason {
                    Text(reason.displayText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if let notes = entry.notes, !notes.isEmpty {
                    Text(notes)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }

            Spacer()

            if entry.isActive {
                Text("Active")
                    .font(.caption2.weight(.medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.orange.opacity(0.15))
                    .foregroundStyle(.orange)
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 2)
    }
}

@MainActor
private final class OOOViewModelWrapper: ObservableObject {
    @Published var vm: OutOfOfficeViewModel?
}
