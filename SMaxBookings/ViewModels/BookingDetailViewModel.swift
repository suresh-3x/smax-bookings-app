import Foundation
import SwiftUI

@MainActor
final class BookingDetailViewModel: ObservableObject {
    @Published var booking: Booking
    @Published var isPerformingAction = false
    @Published var actionError: String?
    @Published var showCancelConfirmation = false
    @Published var showDeclineSheet = false
    @Published var showRescheduleSheet = false
    @Published var declineReason = ""
    @Published var cancellationReason = ""
    @Published var rescheduleDate = Date()
    @Published var actionCompleted = false

    private let service: BookingsService

    init(booking: Booking, service: BookingsService) {
        self.booking = booking
        self.service = service
    }

    var canConfirm: Bool { booking.status == .pending }
    var canDecline: Bool { booking.status == .pending }
    var canCancel: Bool { booking.status == .accepted || booking.status == .pending }
    var canReschedule: Bool { booking.status == .accepted }

    func confirmBooking() async {
        await performAction {
            self.booking = try await self.service.confirmBooking(uid: self.booking.uid)
        }
    }

    func declineBooking() async {
        guard !declineReason.trimmed.isEmpty else {
            actionError = "Please provide a reason for declining."
            return
        }
        await performAction {
            self.booking = try await self.service.declineBooking(uid: self.booking.uid, reason: self.declineReason)
        }
    }

    func cancelBooking() async {
        await performAction {
            self.booking = try await self.service.cancelBooking(
                uid: self.booking.uid,
                reason: self.cancellationReason.trimmed.isEmpty ? nil : self.cancellationReason
            )
        }
    }

    func rescheduleBooking() async {
        await performAction {
            self.booking = try await self.service.rescheduleBooking(
                uid: self.booking.uid,
                newStart: self.rescheduleDate.toISO()
            )
        }
    }

    private func performAction(_ action: @escaping () async throws -> Void) async {
        isPerformingAction = true
        actionError = nil
        do {
            try await action()
            actionCompleted = true
        } catch {
            actionError = error.localizedDescription
        }
        isPerformingAction = false
    }
}
