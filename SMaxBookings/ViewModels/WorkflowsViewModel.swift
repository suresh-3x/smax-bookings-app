import Foundation
import SwiftUI

@MainActor
final class WorkflowsViewModel: ObservableObject {
    @Published var workflows: [Workflow] = []
    @Published var isLoading = false
    @Published var error: CalAPIError?

    private let service: WorkflowsService

    init(service: WorkflowsService) {
        self.service = service
    }

    func loadWorkflows() async {
        isLoading = true
        error = nil
        do {
            workflows = try await service.fetchWorkflows()
        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }
        isLoading = false
    }

    func deleteWorkflow(_ workflow: Workflow) async {
        do {
            try await service.deleteWorkflow(id: workflow.id)
            workflows.removeAll { $0.id == workflow.id }
        } catch {
            self.error = error as? CalAPIError ?? .networkError(error.localizedDescription)
        }
    }

    func refresh() async {
        await loadWorkflows()
    }
}
