import SwiftUI

struct WebhooksListView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var wrapper = WebhooksViewModelWrapper()

    var body: some View {
        Group {
            if let vm = wrapper.vm {
                webhooksContent(vm: vm)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Webhooks")
        .onAppear {
            if wrapper.vm == nil {
                let vm = WebhooksViewModel(service: services.webhooksService)
                wrapper.vm = vm
                Task { await vm.loadWebhooks() }
            }
        }
    }

    @ViewBuilder
    private func webhooksContent(vm: WebhooksViewModel) -> some View {
        Group {
            if vm.isLoading && vm.webhooks.isEmpty {
                LoadingView()
            } else if let error = vm.error, vm.webhooks.isEmpty {
                ErrorView(error: error) { await vm.loadWebhooks() }
            } else if vm.webhooks.isEmpty {
                EmptyStateView(
                    icon: "link",
                    title: "No Webhooks",
                    message: "Add webhooks to receive real-time notifications when bookings are created, updated, or cancelled."
                )
            } else {
                List {
                    ForEach(vm.webhooks) { webhook in
                        NavigationLink(value: webhook) {
                            WebhookRowView(webhook: webhook)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let webhook = vm.webhooks[index]
                            Task { await vm.deleteWebhook(webhook) }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                NavigationLink(value: "create-webhook") {
                    Image(systemName: "plus")
                }
            }
        }
        .navigationDestination(for: Webhook.self) { webhook in
            WebhookDetailView(webhook: webhook)
                .environmentObject(services)
        }
        .navigationDestination(for: String.self) { value in
            if value == "create-webhook" {
                WebhookFormView(webhook: nil)
                    .environmentObject(services)
            }
        }
        .refreshable {
            await vm.refresh()
        }
    }
}

struct WebhookRowView: View {
    let webhook: Webhook

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(webhook.isActive ? Color.green : Color.gray)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 4) {
                Text(webhook.displayName)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                Text(webhook.subscriberUrl)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                Text(webhook.triggersSummary)
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

@MainActor
private final class WebhooksViewModelWrapper: ObservableObject {
    @Published var vm: WebhooksViewModel?
}
