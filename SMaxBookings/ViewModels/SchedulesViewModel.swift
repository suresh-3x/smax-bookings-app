import Foundation
import SwiftUI

@MainActor
final class SchedulesViewModel: ObservableObject {
    @Published var schedules: [Schedule] = []
    @Published var isLoading = false
    @Published var error: CalAPIError?

    private let service: SchedulesService

    init(service: SchedulesService) {
        self.service = service
    }

    func loadSchedules() async {
        isLoading = true
        error = nil
        do {
            schedules = try await service.fetchSchedules()
        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }
        isLoading = false
    }

    func deleteSchedule(_ schedule: Schedule) async {
        do {
            try await service.deleteSchedule(id: schedule.id)
            schedules.removeAll { $0.id == schedule.id }
        } catch {
            self.error = error as? CalAPIError ?? .networkError(error.localizedDescription)
        }
    }

    func refresh() async {
        await loadSchedules()
    }
}
