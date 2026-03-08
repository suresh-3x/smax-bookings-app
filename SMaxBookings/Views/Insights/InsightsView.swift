import SwiftUI

struct InsightsView: View {
    @EnvironmentObject var services: ServiceContainer
    @State private var bookingStats: BookingStats?
    @State private var isLoading = false
    @State private var error: CalAPIError?

    struct BookingStats {
        var total: Int = 0
        var upcoming: Int = 0
        var past: Int = 0
        var cancelled: Int = 0
        var unconfirmed: Int = 0
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                if isLoading {
                    HStack { Spacer(); ProgressView(); Spacer() }
                        .padding(.top, 40)
                } else if let error = error {
                    ErrorView(error: error) { await loadStats() }
                } else if let stats = bookingStats {
                    // Overview Cards
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Booking Overview")
                            .font(.headline)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                            InsightCard(title: "Total", value: "\(stats.total)", icon: "calendar", color: .blue)
                            InsightCard(title: "Upcoming", value: "\(stats.upcoming)", icon: "arrow.forward.circle", color: .green)
                            InsightCard(title: "Completed", value: "\(stats.past)", icon: "checkmark.circle", color: .purple)
                            InsightCard(title: "Cancelled", value: "\(stats.cancelled)", icon: "xmark.circle", color: .red)
                            InsightCard(title: "Pending", value: "\(stats.unconfirmed)", icon: "clock", color: .orange)
                        }
                    }
                    .padding(.horizontal)

                    // Quick Stats
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Quick Stats")
                            .font(.headline)
                            .padding(.horizontal)

                        VStack(spacing: 0) {
                            InsightStatRow(label: "Completion Rate",
                                          value: stats.total > 0 ? "\(Int(Double(stats.past) / Double(stats.total) * 100))%" : "—")
                            Divider()
                            InsightStatRow(label: "Cancellation Rate",
                                          value: stats.total > 0 ? "\(Int(Double(stats.cancelled) / Double(stats.total) * 100))%" : "—")
                            Divider()
                            InsightStatRow(label: "Pending Confirmations",
                                          value: "\(stats.unconfirmed)")
                        }
                        .background(Color.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("Insights")
        .refreshable {
            await loadStats()
        }
        .task {
            if bookingStats == nil {
                await loadStats()
            }
        }
    }

    private func loadStats() async {
        isLoading = true
        error = nil
        do {
            async let upcomingResult = services.bookingsService.fetchBookings(status: "upcoming", take: 100)
            async let pastResult = services.bookingsService.fetchBookings(status: "past", take: 100)
            async let cancelledResult = services.bookingsService.fetchBookings(status: "cancelled", take: 100)
            async let unconfirmedResult = services.bookingsService.fetchBookings(status: "unconfirmed", take: 100)

            let upcoming = try await upcomingResult
            let past = try await pastResult
            let cancelled = try await cancelledResult
            let unconfirmed = try await unconfirmedResult

            bookingStats = BookingStats(
                total: upcoming.count + past.count + cancelled.count + unconfirmed.count,
                upcoming: upcoming.count,
                past: past.count,
                cancelled: cancelled.count,
                unconfirmed: unconfirmed.count
            )
        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }
        isLoading = false
    }
}

struct InsightCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.title2.bold())
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }
}

struct InsightStatRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .font(.subheadline.weight(.semibold))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}
