import SwiftUI

struct WorkflowDetailView: View {
    @EnvironmentObject var services: ServiceContainer
    let workflow: Workflow
    @State private var showEditForm = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text(workflow.name)
                        .font(.title2.bold())

                    HStack(spacing: 12) {
                        Label(workflow.triggerDisplayName, systemImage: "bolt.horizontal")
                            .font(.subheadline)
                            .foregroundStyle(.orange)

                        if !workflow.timeDescription.isEmpty {
                            Label(workflow.timeDescription, systemImage: "clock")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .cardStyle()

                // Steps
                VStack(alignment: .leading, spacing: 12) {
                    Text("Steps (\(workflow.stepCount))")
                        .font(.headline)

                    if let steps = workflow.steps, !steps.isEmpty {
                        ForEach(steps) { step in
                            HStack(spacing: 12) {
                                Text("\(step.stepNumber ?? 0)")
                                    .font(.caption.bold())
                                    .foregroundStyle(.white)
                                    .frame(width: 24, height: 24)
                                    .background(Color.orange)
                                    .clipShape(Circle())

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(step.actionDisplayName)
                                        .font(.subheadline.weight(.medium))
                                    Text(step.templateDisplayName)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                    } else {
                        Text("No steps configured")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .cardStyle()

                // Active On
                if let activeOn = workflow.activeOn, !activeOn.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Active On")
                            .font(.headline)
                        ForEach(Array(activeOn.enumerated()), id: \.offset) { _, item in
                            if let et = item.eventType {
                                Label(et.title ?? et.slug ?? "Unknown", systemImage: "list.bullet.rectangle")
                                    .font(.subheadline)
                            }
                        }
                    }
                    .cardStyle()
                } else if workflow.isActiveOnAll == true {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Active On")
                            .font(.headline)
                        Label("All event types", systemImage: "checkmark.circle.fill")
                            .font(.subheadline)
                            .foregroundStyle(.green)
                    }
                    .cardStyle()
                }
            }
            .padding()
        }
        .navigationTitle("Workflow")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Edit") { showEditForm = true }
            }
        }
        .sheet(isPresented: $showEditForm) {
            NavigationStack {
                WorkflowFormView(workflow: workflow)
                    .environmentObject(services)
            }
        }
    }
}
