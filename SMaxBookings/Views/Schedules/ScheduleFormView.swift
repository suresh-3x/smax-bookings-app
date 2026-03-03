import SwiftUI

struct ScheduleFormView: View {
    @EnvironmentObject var services: ServiceContainer
    @Environment(\.dismiss) private var dismiss
    @StateObject private var wrapper = ScheduleFormWrapper()
    let schedule: Schedule?

    var body: some View {
        Group {
            if let vm = wrapper.vm {
                formContent(vm: vm)
            } else {
                LoadingView()
            }
        }
        .navigationTitle(schedule == nil ? "New Schedule" : "Edit Schedule")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if wrapper.vm == nil {
                wrapper.vm = ScheduleFormViewModel(schedule: schedule, service: services.schedulesService)
            }
        }
    }

    @ViewBuilder
    private func formContent(vm: ScheduleFormViewModel) -> some View {
        Form {
            // Basic info
            Section("Schedule Info") {
                TextField("Schedule Name", text: Binding(get: { vm.name }, set: { vm.name = $0 }))

                Picker("Time Zone", selection: Binding(get: { vm.timeZone }, set: { vm.timeZone = $0 })) {
                    ForEach(ScheduleFormViewModel.commonTimeZones, id: \.self) { tz in
                        Text(tz.components(separatedBy: "/").last?.replacingOccurrences(of: "_", with: " ") ?? tz)
                            .tag(tz)
                    }
                }

                Toggle("Set as Default", isOn: Binding(get: { vm.isDefault }, set: { vm.isDefault = $0 }))
            }

            // Availability Slots
            Section("Availability") {
                ForEach(Array(vm.slots.enumerated()), id: \.element.id) { index, slot in
                    VStack(alignment: .leading, spacing: 8) {
                        // Days
                        HStack(spacing: 4) {
                            DayToggle(label: "M", isOn: binding(for: index, day: \.monday, vm: vm))
                            DayToggle(label: "T", isOn: binding(for: index, day: \.tuesday, vm: vm))
                            DayToggle(label: "W", isOn: binding(for: index, day: \.wednesday, vm: vm))
                            DayToggle(label: "T", isOn: binding(for: index, day: \.thursday, vm: vm))
                            DayToggle(label: "F", isOn: binding(for: index, day: \.friday, vm: vm))
                            DayToggle(label: "S", isOn: binding(for: index, day: \.saturday, vm: vm))
                            DayToggle(label: "S", isOn: binding(for: index, day: \.sunday, vm: vm))
                        }

                        // Time range
                        HStack {
                            DatePicker("From", selection: Binding(
                                get: { vm.slots[index].startTime },
                                set: { vm.slots[index].startTime = $0 }
                            ), displayedComponents: .hourAndMinute)
                            .labelsHidden()

                            Text("–")

                            DatePicker("To", selection: Binding(
                                get: { vm.slots[index].endTime },
                                set: { vm.slots[index].endTime = $0 }
                            ), displayedComponents: .hourAndMinute)
                            .labelsHidden()
                        }
                    }
                    .padding(.vertical, 4)
                }
                .onDelete { offsets in
                    vm.removeSlot(at: offsets)
                }

                Button {
                    vm.addSlot()
                } label: {
                    Label("Add Time Slot", systemImage: "plus.circle")
                }
            }

            // Error
            if let error = vm.error {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel") { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(vm.isEditing ? "Update" : "Create") {
                    Task {
                        await vm.save()
                        if vm.didSaveSuccessfully {
                            dismiss()
                        }
                    }
                }
                .disabled(!vm.isValid || vm.isSaving)
            }
        }
        .disabled(vm.isSaving)
    }

    private func binding(for index: Int, day: WritableKeyPath<ScheduleFormViewModel.EditableSlot, Bool>, vm: ScheduleFormViewModel) -> Binding<Bool> {
        Binding(
            get: { vm.slots[index][keyPath: day] },
            set: { vm.slots[index][keyPath: day] = $0 }
        )
    }
}

struct DayToggle: View {
    let label: String
    @Binding var isOn: Bool

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            Text(label)
                .font(.caption.weight(.semibold))
                .frame(width: 32, height: 32)
                .background(isOn ? Color.calPrimary : Color(.systemGray5))
                .foregroundStyle(isOn ? .white : .primary)
                .clipShape(Circle())
        }
        .buttonStyle(.plain)
    }
}

@MainActor
private final class ScheduleFormWrapper: ObservableObject {
    @Published var vm: ScheduleFormViewModel?
}

#Preview {
    NavigationStack {
        ScheduleFormView(schedule: nil)
            .environmentObject(ServiceContainer(authService: AuthenticationService()))
    }
}
