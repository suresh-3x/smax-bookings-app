import SwiftUI

struct EventTypeFormView: View {
    @EnvironmentObject var services: ServiceContainer
    @Environment(\.dismiss) private var dismiss
    @StateObject private var wrapper = EventTypeFormWrapper()
    let eventType: EventType?

    var body: some View {
        Group {
            if let vm = wrapper.vm {
                // Pass vm to a child view that uses @ObservedObject so SwiftUI
                // tracks vm's @Published properties and re-renders on every change.
                // Without this, onChange/isValid/isSaving all see stale values.
                EventTypeFormContent(vm: vm, dismiss: dismiss)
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
}

// MARK: - Form Content (observes vm directly)

private struct EventTypeFormContent: View {
    @ObservedObject var vm: EventTypeFormViewModel
    let dismiss: DismissAction

    var body: some View {
        Form {
            // Basic Info
            Section("Basic Information") {
                TextField("Title", text: $vm.title)
                    .onChange(of: vm.title) { _, _ in
                        if !vm.isEditing { vm.generateSlug() }
                    }

                HStack {
                    Text("/").foregroundStyle(.secondary)
                    TextField("slug", text: $vm.slug)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }

                VStack(alignment: .leading) {
                    Text("Description")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextEditor(text: $vm.description)
                        .frame(minHeight: 80)
                }
            }

            // Duration & Timing
            Section("Duration & Timing") {
                Picker("Duration", selection: $vm.lengthInMinutes) {
                    ForEach(EventTypeFormViewModel.durationOptions, id: \.self) { mins in
                        Text(mins >= 60
                             ? "\(mins / 60)h\(mins % 60 > 0 ? " \(mins % 60)m" : "")"
                             : "\(mins) min")
                            .tag(mins)
                    }
                }

                Stepper("Buffer Before: \(vm.beforeEventBuffer) min",
                        value: $vm.beforeEventBuffer, in: 0...120, step: 5)

                Stepper("Buffer After: \(vm.afterEventBuffer) min",
                        value: $vm.afterEventBuffer, in: 0...120, step: 5)
            }

            // Options
            Section("Options") {
                Toggle("Hidden", isOn: $vm.hidden)
                Toggle("Disable Guests", isOn: $vm.disableGuests)
                Toggle("Requires Confirmation", isOn: $vm.requiresConfirmation)
            }

            // Error
            if let error = vm.error {
                Section {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                        .font(.callout)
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
        .overlay {
            if vm.isSaving {
                Color.black.opacity(0.1).ignoresSafeArea()
                ProgressView("Saving...")
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

// MARK: - Wrapper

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
