import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var authService: AuthenticationService
    @EnvironmentObject var services: ServiceContainer
    @StateObject private var profileVM: ProfileViewModelWrapper = ProfileViewModelWrapper()
    @State private var showServerConfig = false
    @State private var showDisconnectConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                // Profile Section
                Section {
                    if let user = profileVM.vm?.user ?? authService.currentUser {
                        HStack(spacing: 12) {
                            if let avatarUrl = user.avatarUrl, let url = URL(string: avatarUrl) {
                                AsyncImage(url: url) { image in
                                    image.resizable().scaledToFill()
                                } placeholder: {
                                    profileInitials(for: user)
                                }
                                .frame(width: 56, height: 56)
                                .clipShape(Circle())
                            } else {
                                profileInitials(for: user)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.displayName)
                                    .font(.headline)
                                Text(user.email)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                if let username = user.username {
                                    Text("@\(username)")
                                        .font(.caption)
                                        .foregroundStyle(.tertiary)
                                }
                            }
                        }
                        .padding(.vertical, 4)

                        if let tz = user.timeZone {
                            Label(tz, systemImage: "globe")
                                .font(.subheadline)
                        }
                        if let timeFormat = user.timeFormat {
                            Label("\(timeFormat)-hour format", systemImage: "clock")
                                .font(.subheadline)
                        }
                        if let weekStart = user.weekStart {
                            Label("Week starts on \(weekStart)", systemImage: "calendar")
                                .font(.subheadline)
                        }
                    } else if let error = profileVM.vm?.error {
                        VStack(spacing: 8) {
                            Text(error.localizedDescription)
                                .foregroundStyle(.red)
                                .multilineTextAlignment(.center)
                            Button("Retry") {
                                Task {
                                    if let vm = profileVM.vm {
                                        await vm.loadProfile()
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.vertical, 8)
                    } else {
                        HStack {
                            ProgressView()
                                .controlSize(.small)
                            Text("Loading profile...")
                                .foregroundStyle(.secondary)
                        }
                    }
                } header: {
                    Text("Profile")
                }

                // Server Configuration
                Section("Server") {
                    LabeledContent("URL") {
                        Text(authService.baseURL ?? "Not set")
                            .font(.caption.monospaced())
                            .lineLimit(1)
                    }

                    LabeledContent("API Key") {
                        Text(authService.maskedAPIKey)
                            .font(.caption.monospaced())
                    }

                    Button {
                        showServerConfig = true
                    } label: {
                        Label("Edit Server Settings", systemImage: "gear")
                    }
                }

                // About
                Section("About") {
                    LabeledContent("App Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    LabeledContent("API Version", value: "v2")
                    LabeledContent("Platform", value: "Cal.com")
                }

                // Disconnect
                Section {
                    Button(role: .destructive) {
                        showDisconnectConfirmation = true
                    } label: {
                        Label("Disconnect", systemImage: "link.badge.plus")
                            .foregroundStyle(.red)
                    }
                } footer: {
                    Text("Disconnecting will remove your server URL and API key from this device.")
                }
            }
            .navigationTitle("Settings")
            .task {
                if profileVM.vm == nil {
                    let vm = ProfileViewModel(service: services.userService)
                    profileVM.vm = vm
                    await vm.loadProfile()
                }
            }
            .sheet(isPresented: $showServerConfig) {
                NavigationStack {
                    ServerConfigurationView(viewModel: SettingsViewModel(authService: authService))
                        .navigationTitle("Server Settings")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button("Done") { showServerConfig = false }
                            }
                        }
                }
            }
            .alert("Disconnect", isPresented: $showDisconnectConfirmation) {
                Button("Disconnect", role: .destructive) {
                    authService.clearConfiguration()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to disconnect from this Cal.com instance? You'll need to re-enter your server URL and API key to reconnect.")
            }
        }
    }

    private func profileInitials(for user: User) -> some View {
        Text(user.initials)
            .font(.title2.bold())
            .foregroundStyle(.white)
            .frame(width: 56, height: 56)
            .background(Color.accentColor)
            .clipShape(Circle())
    }
}

@MainActor
private final class ProfileViewModelWrapper: ObservableObject {
    @Published var vm: ProfileViewModel?
}

#Preview {
    SettingsView()
        .environmentObject(AuthenticationService())
        .environmentObject(ServiceContainer(authService: AuthenticationService()))
}
