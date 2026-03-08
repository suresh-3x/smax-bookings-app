import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authService: AuthenticationService

    var body: some View {
        Group {
            switch authService.connectionState {
            case .unchecked:
                if authService.isConfigured {
                    // Credentials exist — verify them on launch
                    LoadingView(message: "Connecting...")
                        .task { await authService.checkStoredConnection() }
                } else {
                    OnboardingContentView(authService: authService)
                }

            case .connecting:
                LoadingView(message: "Connecting...")

            case .connected:
                MainTabView()
                    .environmentObject(ServiceContainer(authService: authService))

            case .failed(let reason):
                ConnectionFailedView(reason: reason, authService: authService)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authService.isConnected)
    }
}

/// Shown when stored credentials exist but the API is unreachable.
struct ConnectionFailedView: View {
    let reason: String
    let authService: AuthenticationService

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "wifi.exclamationmark")
                    .font(.system(size: 56))
                    .foregroundStyle(.orange)

                VStack(spacing: 8) {
                    Text("Cannot Connect")
                        .font(.title2.bold())
                    Text(reason)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                VStack(spacing: 12) {
                    Button {
                        Task { await authService.checkStoredConnection() }
                    } label: {
                        Label("Retry", systemImage: "arrow.clockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Button(role: .destructive) {
                        authService.clearConfiguration()
                    } label: {
                        Text("Change Server Settings")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
                .padding(.horizontal, 32)
            }
            .navigationTitle("Connection Error")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject var services: ServiceContainer

    var body: some View {
        TabView {
            DashboardContentView()
                .tabItem {
                    Label("Dashboard", systemImage: "square.grid.2x2")
                }

            BookingsListView()
                .tabItem {
                    Label("Bookings", systemImage: "calendar")
                }

            EventTypesListView()
                .tabItem {
                    Label("Events", systemImage: "list.bullet.rectangle")
                }

            SchedulesListView()
                .tabItem {
                    Label("Availability", systemImage: "clock")
                }

            MoreView()
                .tabItem {
                    Label("More", systemImage: "ellipsis.circle")
                }
        }
        .environmentObject(services)
        .environmentObject(services.authService)
    }
}

#Preview("Unconfigured") {
    ContentView()
        .environmentObject(AuthenticationService())
}
