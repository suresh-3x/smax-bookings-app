import SwiftUI

struct TeamsListView: View {
    @EnvironmentObject var services: ServiceContainer
    @State private var teams: [Team] = []
    @State private var isLoading = false
    @State private var error: CalAPIError?

    var body: some View {
        NavigationStack {
            Group {
                if isLoading && teams.isEmpty {
                    LoadingView()
                } else if let error = error, teams.isEmpty {
                    ErrorView(error: error) { await loadTeams() }
                } else if teams.isEmpty {
                    EmptyStateView(
                        icon: "person.3",
                        title: "No Teams",
                        message: "Teams require an organization. Set up your organization in Cal.com to manage teams."
                    )
                } else {
                    List(teams) { team in
                        NavigationLink(value: team) {
                            HStack(spacing: 12) {
                                Image(systemName: "person.3.fill")
                                    .foregroundStyle(Color.accentColor)
                                    .font(.title3)
                                    .frame(width: 36)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(team.displayName)
                                        .font(.body.weight(.medium))
                                    if let bio = team.bio, !bio.isEmpty {
                                        Text(bio)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                            .lineLimit(1)
                                    }
                                }

                                Spacer()

                                Text("\(team.memberCount)")
                                    .font(.caption.weight(.medium))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color(.systemGray5))
                                    .clipShape(Capsule())
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Teams")
            .navigationDestination(for: Team.self) { team in
                TeamDetailView(team: team)
            }
            .refreshable {
                await loadTeams()
            }
            .task {
                if teams.isEmpty {
                    await loadTeams()
                }
            }
        }
    }

    private func loadTeams() async {
        guard let user = services.authService.currentUser,
              let orgId = user.organizationId else {
            error = nil
            teams = []
            return
        }

        isLoading = true
        error = nil
        do {
            teams = try await services.teamsService.fetchTeams(orgId: orgId)
        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }
        isLoading = false
    }
}

#Preview {
    TeamsListView()
        .environmentObject(ServiceContainer(authService: AuthenticationService()))
}
