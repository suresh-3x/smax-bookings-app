import SwiftUI

extension Color {
    static let calPrimary = Color.accentColor
    static let calBackground = Color(uiColor: .systemGroupedBackground)
    static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)

    // Status colors
    static let statusAccepted = Color.green
    static let statusPending = Color.orange
    static let statusCancelled = Color.red
    static let statusRejected = Color.gray
    static let statusRescheduled = Color.blue

    static func forBookingStatus(_ status: BookingStatus) -> Color {
        switch status {
        case .accepted: return .statusAccepted
        case .pending: return .statusPending
        case .cancelled: return .statusCancelled
        case .rejected: return .statusRejected
        case .rescheduled: return .statusRescheduled
        }
    }
}
