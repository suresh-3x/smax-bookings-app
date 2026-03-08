import SwiftUI

struct WorkflowFormView: View {
    @EnvironmentObject var services: ServiceContainer
    @Environment(\.dismiss) private var dismiss
    @StateObject private var wrapper = WorkflowFormWrapper()
    let workflow: Workflow?

    var body: some View {
        Group {
            if let vm = wrapper.vm {
                formContent(vm: vm)
            } else {
                LoadingView()
            }
        }
        .navigationTitle(workflow == nil ? "New Workflow" : "Edit Workflow")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if wrapper.vm == nil {
                wrapper.vm = WorkflowFormViewModel(workflow: workflow, service: services.workflowsService)
            }
        }
    }

    @ViewBuilder
    private func formContent(vm: WorkflowFormViewModel) -> some View {
        Form {
            Section("Name") {
                TextField("Workflow name", text: Binding(get: { vm.name }, set: { vm.name = $0 }))
            }

            Section("Trigger") {
                Picker("When", selection: Binding(get: { vm.trigger }, set: { vm.trigger = $0 })) {
                    ForEach(WorkflowFormViewModel.triggerOptions, id: \.0) { value, label in
                        Text(label).tag(value)
                    }
                }

                if vm.trigger == "BEFORE_EVENT" || vm.trigger == "AFTER_EVENT" {
                    Stepper("Time: \(vm.time) \(vm.timeUnit.lowercased())(s)",
                            value: Binding(get: { vm.time }, set: { vm.time = $0 }),
                            in: 1...60)

                    Picker("Unit", selection: Binding(get: { vm.timeUnit }, set: { vm.timeUnit = $0 })) {
                        ForEach(WorkflowFormViewModel.timeUnitOptions, id: \.self) { unit in
                            Text(unit.capitalized).tag(unit)
                        }
                    }
                }
            }

            Section {
                ForEach(Array(vm.steps.enumerated()), id: \.element.id) { index, step in
                    VStack(alignment: .leading, spacing: 8) {
                        Picker("Action", selection: Binding(
                            get: { vm.steps[index].action },
                            set: { vm.steps[index].action = $0 }
                        )) {
                            ForEach(WorkflowFormViewModel.actionOptions, id: \.0) { value, label in
                                Text(label).tag(value)
                            }
                        }
                    }
                }
                .onDelete { vm.removeStep(at: $0) }

                Button {
                    vm.addStep()
                } label: {
                    Label("Add Step", systemImage: "plus.circle")
                }
            } header: {
                Text("Steps")
            }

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
                        if vm.didSaveSuccessfully { dismiss() }
                    }
                }
                .disabled(!vm.isValid || vm.isSaving)
            }
        }
        .disabled(vm.isSaving)
    }
}

@MainActor
private final class WorkflowFormWrapper: ObservableObject {
    @Published var vm: WorkflowFormViewModel?
}
