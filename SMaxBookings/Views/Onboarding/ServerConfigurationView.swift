import SwiftUI

struct ServerConfigurationView: View {
    @ObservedObject var viewModel: SettingsViewModel
    var onSuccess: (() -> Void)?

    var body: some View {
        Form {
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Server URL")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    TextField("localhost:3000 or https://cal.example.com", text: $viewModel.baseURL)
                        .keyboardType(.URL)
                        .textContentType(.URL)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("API Key")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    SecureField("cal_live_...", text: $viewModel.apiKey)
                        .textContentType(.password)
                        .autocapitalization(.none)
                        .disableAutocorrection(true)
                }
            } header: {
                Text("Connection")
            } footer: {
                Text("Enter your self-hosted Cal.com server URL and API key. You can find your API key in Cal.com Settings > Developer > API Keys.")
            }

            Section {
                Button {
                    Task {
                        await viewModel.saveAndValidate()
                        if viewModel.validationSuccess {
                            onSuccess?()
                        }
                    }
                } label: {
                    HStack {
                        if viewModel.isValidating {
                            ProgressView()
                                .controlSize(.small)
                            Text("Testing connection...")
                        } else {
                            Image(systemName: "link")
                            Text("Test & Connect")
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
                .disabled(!viewModel.isValid || viewModel.isValidating)
            }

            if let error = viewModel.validationError {
                Section {
                    Label {
                        Text(error)
                            .font(.callout)
                    } icon: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.red)
                    }
                }
            }

            if viewModel.validationSuccess, let user = viewModel.validatedUser {
                Section("Connected") {
                    Label {
                        VStack(alignment: .leading) {
                            Text(user.displayName)
                                .font(.body.weight(.medium))
                            Text(user.email)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.green)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        ServerConfigurationView(viewModel: SettingsViewModel(authService: AuthenticationService()))
            .navigationTitle("Server Setup")
    }
}
