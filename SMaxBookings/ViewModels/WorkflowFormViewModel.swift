import Foundation
import SwiftUI

@MainActor
final class WorkflowFormViewModel: ObservableObject {
    @Published var name = ""
    @Published var trigger = "NEW_EVENT"
    @Published var time = 10
    @Published var timeUnit = "MINUTE"
    @Published var steps: [EditableStep] = []

    @Published var isSaving = false
    @Published var error: String?
    @Published var didSaveSuccessfully = false

    let editingWorkflow: Workflow?
    private let service: WorkflowsService

    var isEditing: Bool { editingWorkflow != nil }

    var isValid: Bool { !name.trimmed.isEmpty }

    static let triggerOptions = [
        ("NEW_EVENT", "New Booking"),
        ("BEFORE_EVENT", "Before Event"),
        ("AFTER_EVENT", "After Event"),
        ("RESCHEDULE_EVENT", "Rescheduled"),
        ("CANCEL_EVENT", "Cancelled")
    ]

    static let timeUnitOptions = ["MINUTE", "HOUR", "DAY"]

    static let actionOptions = [
        ("EMAIL_HOST", "Email Host"),
        ("EMAIL_ATTENDEE", "Email Attendee"),
        ("SMS_ATTENDEE", "SMS Attendee")
    ]

    struct EditableStep: Identifiable {
        let id = UUID()
        var action: String = "EMAIL_HOST"
        var template: String = "REMINDER"
    }

    init(workflow: Workflow? = nil, service: WorkflowsService) {
        self.editingWorkflow = workflow
        self.service = service

        if let wf = workflow {
            self.name = wf.name
            self.trigger = wf.trigger ?? "NEW_EVENT"
            self.time = wf.time ?? 10
            self.timeUnit = wf.timeUnit ?? "MINUTE"
            if let existingSteps = wf.steps {
                self.steps = existingSteps.map { step in
                    var es = EditableStep()
                    es.action = step.action ?? "EMAIL_HOST"
                    es.template = step.template ?? "REMINDER"
                    return es
                }
            }
        }
    }

    func addStep() {
        steps.append(EditableStep())
    }

    func removeStep(at offsets: IndexSet) {
        steps.remove(atOffsets: offsets)
    }

    func save() async {
        guard isValid else {
            error = "Please enter a workflow name."
            return
        }
        isSaving = true
        error = nil
        do {
            if let existing = editingWorkflow {
                let request = UpdateWorkflowRequest(
                    name: name.trimmed,
                    trigger: trigger,
                    time: time,
                    timeUnit: timeUnit
                )
                _ = try await service.updateWorkflow(id: existing.id, request)
            } else {
                let stepRequests = steps.map { step in
                    CreateWorkflowStepRequest(action: step.action, template: step.template)
                }
                let request = CreateWorkflowRequest(
                    name: name.trimmed,
                    trigger: trigger,
                    time: time,
                    timeUnit: timeUnit,
                    steps: stepRequests.isEmpty ? nil : stepRequests
                )
                _ = try await service.createWorkflow(request)
            }
            didSaveSuccessfully = true
        } catch {
            self.error = error.localizedDescription
        }
        isSaving = false
    }
}
