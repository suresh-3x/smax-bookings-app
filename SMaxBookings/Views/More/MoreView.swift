import SwiftUI

struct MoreView: View {
    @EnvironmentObject var services: ServiceContainer
    @EnvironmentObject var authService: AuthenticationService

    var body: some View {
        NavigationStack {
            List {
                Section("Organization") {
                    NavigationLink {
                        TeamsListView()
                            .environmentObject(services)
                    } label: {
                        Label("Teams", systemImage: "person.3")
                    }
                }

                Section("Automation") {
                    NavigationLink {
                        WorkflowsListView()
                            .environmentObject(services)
                    } label: {
                        Label("Workflows", systemImage: "bolt.horizontal")
                    }

                    NavigationLink {
                        WebhooksListView()
                            .environmentObject(services)
                    } label: {
                        Label("Webhooks", systemImage: "link")
                    }
                }

                Section("Scheduling") {
                    NavigationLink {
                        OutOfOfficeView()
                            .environmentObject(services)
                    } label: {
                        Label("Out of Office", systemImage: "sun.horizon")
                    }

                    NavigationLink {
                        CalendarsView()
                            .environmentObject(services)
                    } label: {
                        Label("Calendars", systemImage: "calendar.badge.checkmark")
                    }
                }

                Section("Analytics") {
                    NavigationLink {
                        InsightsView()
                            .environmentObject(services)
                    } label: {
                        Label("Insights", systemImage: "chart.bar")
                    }
                }

                Section("Account") {
                    NavigationLink {
                        SettingsView()
                            .environmentObject(services)
                            .environmentObject(authService)
                    } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("More")
        }
    }
}
