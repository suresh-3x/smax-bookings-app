import SwiftUI

struct ContentView: View {
    @EnvironmentObject var authService: AuthenticationService

    var body: some View {
        Group {
            if authService.isConfigured {
                MainTabView()
                    .environmentObject(ServiceContainer(authService: authService))
            } else {
                OnboardingContentView(authService: authService)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: authService.isConfigured)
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

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .environmentObject(services)
        .environmentObject(services.authService)
    }
}

#Preview("Configured") {
    ContentView()
        .environmentObject(AuthenticationService())
}

#Preview("Not Configured") {
    ContentView()
        .environmentObject(AuthenticationService())
}
