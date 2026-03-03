import SwiftUI

struct OnboardingContentView: View {
    let authService: AuthenticationService
    @StateObject private var viewModel: SettingsViewModel

    init(authService: AuthenticationService) {
        self.authService = authService
        _viewModel = StateObject(wrappedValue: SettingsViewModel(authService: authService))
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 16) {
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 60))
                        .foregroundStyle(Color.accentColor)
                        .padding(.top, 40)

                    Text("Smax")
                        .font(.largeTitle.bold())

                    Text("Connect to your Cal.com instance to manage bookings, events, and schedules.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.bottom, 16)

                // Server configuration form
                ServerConfigurationView(viewModel: viewModel)
            }
            .navigationTitle("Welcome")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    OnboardingContentView(authService: AuthenticationService())
}
