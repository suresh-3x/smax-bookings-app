import Foundation
import SwiftUI

@MainActor
final class BookingsViewModel: ObservableObject {
    enum Filter: String, CaseIterable, Identifiable {
        case upcoming
        case past
        case cancelled
        case unconfirmed

        var id: String { rawValue }
        var displayName: String { rawValue.capitalized }

        var apiStatus: String { rawValue }
    }

    @Published var bookings: [Booking] = []
    @Published var isLoading = false
    @Published var error: CalAPIError?
    @Published var selectedFilter: Filter = .upcoming
    @Published var searchText = ""

    private let service: BookingsService

    init(service: BookingsService) {
        self.service = service
    }

    var filteredBookings: [Booking] {
        guard !searchText.isEmpty else { return bookings }
        return bookings.filter { booking in
            booking.title.localizedCaseInsensitiveContains(searchText) ||
            (booking.attendees?.contains { $0.name.localizedCaseInsensitiveContains(searchText) || $0.email.localizedCaseInsensitiveContains(searchText) } ?? false)
        }
    }

    func loadBookings() async {
        isLoading = true
        error = nil
        do {
            bookings = try await service.fetchBookings(status: selectedFilter.apiStatus)
        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }
        isLoading = false
    }

    func refresh() async {
        await loadBookings()
    }
}
