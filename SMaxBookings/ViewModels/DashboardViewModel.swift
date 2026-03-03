import Foundation
import SwiftUI

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var user: User?
    @Published var upcomingBookings: [Booking] = []
    @Published var unconfirmedCount = 0
    @Published var todayBookingsCount = 0
    @Published var eventTypesCount = 0
    @Published var isLoading = false
    @Published var error: CalAPIError?

    private let bookingsService: BookingsService
    private let eventTypesService: EventTypesService
    private let userService: UserService

    init(bookingsService: BookingsService, eventTypesService: EventTypesService, userService: UserService) {
        self.bookingsService = bookingsService
        self.eventTypesService = eventTypesService
        self.userService = userService
    }

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = user?.name?.components(separatedBy: " ").first ?? ""
        let greetingText: String
        switch hour {
        case 5..<12: greetingText = "Good morning"
        case 12..<17: greetingText = "Good afternoon"
        case 17..<22: greetingText = "Good evening"
        default: greetingText = "Good night"
        }
        return name.isEmpty ? greetingText : "\(greetingText), \(name)"
    }

    func loadDashboard() async {
        isLoading = true
        error = nil

        do {
            async let userResult = userService.fetchProfile()
            async let upcomingResult = bookingsService.fetchBookings(status: "upcoming", take: Constants.Defaults.dashboardBookingsLimit)
            async let unconfirmedResult = bookingsService.fetchBookings(status: "unconfirmed", take: 100)
            async let eventTypesResult = eventTypesService.fetchEventTypes()

            user = try await userResult
            upcomingBookings = try await upcomingResult

            let unconfirmed = try await unconfirmedResult
            unconfirmedCount = unconfirmed.count

            let eventTypes = try await eventTypesResult
            eventTypesCount = eventTypes.count

            todayBookingsCount = upcomingBookings.filter { booking in
                guard let date = Date.fromISO(booking.start) else { return false }
                return date.isToday
            }.count

        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }

        isLoading = false
    }
}
