import SwiftUI

struct WorkflowsListView: View {
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var wrapper = WorkflowsViewModelWrapper()

    var body: some View {
        Group {
            if let vm = wrapper.vm {
                workflowsContent(vm: vm)
            } else {
                LoadingView()
            }
        }
        .navigationTitle("Workflows")
        .onAppear {
            if wrapper.vm == nil {
                let vm = WorkflowsViewModel(service: services.workflowsService)
                wrapper.vm = vm
                Task { await vm.loadWorkflows() }
            }
        }
    }

    @ViewBuilder
    private func workflowsContent(vm: WorkflowsViewModel) -> some View {
        Group {
            if vm.isLoading && vm.workflows.isEmpty {
                LoadingView()
            } else if let error = vm.error, vm.workflows.isEmpty {
                ErrorView(error: error) { await vm.loadWorkflows() }
            } else if vm.workflows.isEmpty {
                EmptyStateView(
                    icon: "bolt.horizontal",
                    title: "No Workflows",
                    message: "Create automation workflows to send reminders, notifications, and more."
                )
            } else {
                List {
                    ForEach(vm.workflows) { workflow in
                        NavigationLink(value: workflow) {
                            WorkflowRowView(workflow: workflow)
                        }
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            let workflow = vm.workflows[index]
                            Task { await vm.deleteWorkflow(workflow) }
                        }
                    }
                }
                .listStyle(.plain)
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                NavigationLink(value: "create-workflow") {
                    Image(systemName: "plus")
                }
            }
        }
        .navigationDestination(for: Workflow.self) { workflow in
            WorkflowDetailView(workflow: workflow)
                .environmentObject(services)
        }
        .navigationDestination(for: String.self) { value in
            if value == "create-workflow" {
                WorkflowFormView(workflow: nil)
                    .environmentObject(services)
            }
        }
        .refreshable {
            await vm.refresh()
        }
    }
}

struct WorkflowRowView: View {
    let workflow: Workflow

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "bolt.horizontal.fill")
                .foregroundStyle(.orange)
                .font(.title3)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 4) {
                Text(workflow.name)
                    .font(.body.weight(.medium))
                    .lineLimit(1)

                HStack(spacing: 8) {
                    Text(workflow.triggerDisplayName)
                        .font(.caption)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.orange.opacity(0.1))
                        .clipShape(Capsule())

                    if !workflow.timeDescription.isEmpty {
                        Text(workflow.timeDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer()

            if workflow.stepCount > 0 {
                Text("\(workflow.stepCount) steps")
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(.systemGray5))
                    .clipShape(Capsule())
            }
        }
        .padding(.vertical, 4)
    }
}

@MainActor
private final class WorkflowsViewModelWrapper: ObservableObject {
    @Published var vm: WorkflowsViewModel?
}
