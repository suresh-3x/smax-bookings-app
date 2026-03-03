import SwiftUI

struct EventTypeFormView: View {
    @EnvironmentObject var services: ServiceContainer
    @Environment(\.dismiss) private var dismiss
    @StateObject private var wrapper = EventTypeFormWrapper()
    let eventType: EventType?

    var body: some View {
        Group {
            if let vm = wrapper.vm {
                formContent(vm: vm)
            } else {
                LoadingView()
            }
        }
        .navigationTitle(eventType == nil ? "New Event Type" : "Edit Event Type")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if wrapper.vm == nil {
                wrapper.vm = EventTypeFormViewModel(eventType: eventType, service: services.eventTypesService)
            }
        }
    }

    @ViewBuilder
    private func formContent(vm: EventTypeFormViewModel) -> some View {
        Form {
            // Basic Info
            Section("Basic Information") {
                TextField("Title", text: Binding(get: { vm.title }, set: { vm.title = $0 }))
                    .onChange(of: vm.title) { _, _ in
                        if !vm.isEditing {
                            vm.generateSlug()
                        }
                    }

                HStack {
                    Text("/")
                        .foregroundStyle(.secondary)
                    TextField("slug", text: Binding(get: { vm.slug }, set: { vm.slug = $0 }))
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }

                VStack(alignment: .leading) {
                    Text("Description")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextEditor(text: Binding(get: { vm.description }, set: { vm.description = $0 }))
                        .frame(minHeight: 80)
                }
            }

            // Timing
            Section("Duration & Timing") {
                Picker("Duration", selection: Binding(get: { vm.lengthInMinutes }, set: { vm.lengthInMinutes = $0 })) {
                    ForEach(EventTypeFormViewModel.durationOptions, id: \.self) { mins in
                        Text(mins >= 60 ? "\(mins / 60)h\(mins % 60 > 0 ? " \(mins % 60)m" : "")" : "\(mins) min")
                            .tag(mins)
                    }
                }

                Stepper("Buffer Before: \(vm.beforeEventBuffer) min",
                        value: Binding(get: { vm.beforeEventBuffer }, set: { vm.beforeEventBuffer = $0 }),
                        in: 0...120, step: 5)

                Stepper("Buffer After: \(vm.afterEventBuffer) min",
                        value: Binding(get: { vm.afterEventBuffer }, set: { vm.afterEventBuffer = $0 }),
                        in: 0...120, step: 5)
            }

            // Options
            Section("Options") {
                Toggle("Hidden", isOn: Binding(get: { vm.hidden }, set: { vm.hidden = $0 }))
                Toggle("Disable Guests", isOn: Binding(get: { vm.disableGuests }, set: { vm.disableGuests = $0 }))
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
        .overlay {
            if vm.isSaving {
                Color.black.opacity(0.1)
                    .ignoresSafeArea()
                ProgressView("Saving...")
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

@MainActor
private final class EventTypeFormWrapper: ObservableObject {
    @Published var vm: EventTypeFormViewModel?
}

#Preview {
    NavigationStack {
        EventTypeFormView(eventType: nil)
            .environmentObject(ServiceContainer(authService: AuthenticationService()))
    }
}
