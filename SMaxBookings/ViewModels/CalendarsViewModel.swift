import Foundation
import SwiftUI

@MainActor
final class CalendarsViewModel: ObservableObject {
    @Published var connectedCalendars: [ConnectedCalendar] = []
    @Published var isLoading = false
    @Published var error: CalAPIError?

    private let service: CalendarsService

    init(service: CalendarsService) {
        self.service = service
    }

    var totalCalendarsCount: Int {
        connectedCalendars.reduce(0) { $0 + ($1.calendars?.count ?? 0) }
    }

    var selectedCalendarsCount: Int {
        connectedCalendars.reduce(0) { sum, cc in
            sum + (cc.calendars?.filter { $0.isSelected ?? false }.count ?? 0)
        }
    }

    func loadCalendars() async {
        isLoading = true
        error = nil
        do {
            connectedCalendars = try await service.fetchConnectedCalendars()
        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }
        isLoading = false
    }

    func refresh() async {
        await loadCalendars()
    }
}
