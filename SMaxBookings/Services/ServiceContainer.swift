import Foundation
import SwiftUI

@MainActor
final class ServiceContainer: ObservableObject {
    let authService: AuthenticationService
    let apiClient: CalAPIClient
    let bookingsService: BookingsService
    let eventTypesService: EventTypesService
    let schedulesService: SchedulesService
    let userService: UserService
    let teamsService: TeamsService
    let workflowsService: WorkflowsService
    let webhooksService: WebhooksService
    let outOfOfficeService: OutOfOfficeService
    let calendarsService: CalendarsService

    init(authService: AuthenticationService) {
        self.authService = authService
        self.apiClient = CalAPIClient(authService: authService)
        self.bookingsService = BookingsService(client: apiClient)
        self.eventTypesService = EventTypesService(client: apiClient)
        self.schedulesService = SchedulesService(client: apiClient)
        self.userService = UserService(client: apiClient)
        self.teamsService = TeamsService(client: apiClient)
        self.workflowsService = WorkflowsService(client: apiClient)
        self.webhooksService = WebhooksService(client: apiClient)
        self.outOfOfficeService = OutOfOfficeService(client: apiClient)
        self.calendarsService = CalendarsService(client: apiClient)
    }
}
