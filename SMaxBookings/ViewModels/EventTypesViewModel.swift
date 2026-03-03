import Foundation
import SwiftUI

@MainActor
final class EventTypesViewModel: ObservableObject {
    @Published var eventTypes: [EventType] = []
    @Published var isLoading = false
    @Published var error: CalAPIError?
    @Published var showDeleteConfirmation = false
    @Published var eventTypeToDelete: EventType?

    private let service: EventTypesService

    init(service: EventTypesService) {
        self.service = service
    }

    func loadEventTypes() async {
        isLoading = true
        error = nil
        do {
            eventTypes = try await service.fetchEventTypes()
        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }
        isLoading = false
    }

    func deleteEventType(_ eventType: EventType) async {
        do {
            _ = try await service.deleteEventType(id: eventType.id)
            eventTypes.removeAll { $0.id == eventType.id }
        } catch {
            self.error = error as? CalAPIError ?? .networkError(error.localizedDescription)
        }
    }

    func refresh() async {
        await loadEventTypes()
    }
}
