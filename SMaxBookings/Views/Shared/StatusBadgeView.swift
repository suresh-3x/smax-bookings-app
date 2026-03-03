import SwiftUI

struct StatusBadgeView: View {
    let status: BookingStatus

    private var color: Color {
        Color.forBookingStatus(status)
    }

    var body: some View {
        Text(status.displayName)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

#Preview {
    VStack(spacing: 8) {
        ForEach(BookingStatus.allCases, id: \.self) { status in
            StatusBadgeView(status: status)
        }
    }
}
