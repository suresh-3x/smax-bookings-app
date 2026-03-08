import Foundation

final class WorkflowsService: Sendable {
    private let client: CalAPIClient

    init(client: CalAPIClient) {
        self.client = client
    }

    func fetchWorkflows() async throws -> [Workflow] {
        return try await client.request(.listWorkflows)
    }

    func getWorkflow(id: Int) async throws -> Workflow {
        return try await client.request(.getWorkflow(id: id))
    }

    func createWorkflow(_ request: CreateWorkflowRequest) async throws -> Workflow {
        return try await client.request(.createWorkflow(body: request))
    }

    func updateWorkflow(id: Int, _ request: UpdateWorkflowRequest) async throws -> Workflow {
        return try await client.request(.updateWorkflow(id: id, body: request))
    }

    func deleteWorkflow(id: Int) async throws {
        try await client.requestVoid(.deleteWorkflow(id: id))
    }
}
