import SwiftUI

struct WebhookFormView: View {
    @EnvironmentObject var services: ServiceContainer
    @Environment(\.dismiss) private var dismiss
    @StateObject private var wrapper = WebhookFormWrapper()
    let webhook: Webhook?

    var body: some View {
        Group {
            if let vm = wrapper.vm {
                formContent(vm: vm)
            } else {
                LoadingView()
            }
        }
        .navigationTitle(webhook == nil ? "New Webhook" : "Edit Webhook")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            if wrapper.vm == nil {
                wrapper.vm = WebhookFormViewModel(webhook: webhook, service: services.webhooksService)
            }
        }
    }

    @ViewBuilder
    private func formContent(vm: WebhookFormViewModel) -> some View {
        Form {
            Section("Endpoint URL") {
                TextField("https://example.com/webhook", text: Binding(get: { vm.subscriberUrl }, set: { vm.subscriberUrl = $0 }))
                    .keyboardType(.URL)
                    .textContentType(.URL)
                    .autocapitalization(.none)
                    .disableAutocorrection(true)
            }

            Section("Event Triggers") {
                ForEach(WebhookFormViewModel.availableTriggers, id: \.0) { value, label in
                    Toggle(label, isOn: Binding(
                        get: { vm.selectedTriggers.contains(value) },
                        set: { isOn in
                            if isOn { vm.selectedTriggers.insert(value) }
                            else { vm.selectedTriggers.remove(value) }
                        }
                    ))
                }
            }

            Section("Options") {
                Toggle("Active", isOn: Binding(get: { vm.active }, set: { vm.active = $0 }))

                VStack(alignment: .leading, spacing: 4) {
                    Text("Secret (optional)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    SecureField("Signing secret", text: Binding(get: { vm.secret }, set: { vm.secret = $0 }))
                }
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
private final class WebhookFormWrapper: ObservableObject {
    @Published var vm: WebhookFormViewModel?
}
