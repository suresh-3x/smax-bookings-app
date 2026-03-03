import SwiftUI

struct ErrorView: View {
    let message: String
    var retryAction: (() async -> Void)?

    init(error: Error, retryAction: (() async -> Void)? = nil) {
        self.message = error.localizedDescription
        self.retryAction = retryAction
    }

    init(message: String, retryAction: (() async -> Void)? = nil) {
        self.message = message
        self.retryAction = retryAction
    }

    var body: some View {
        ContentUnavailableView {
            Label("Something Went Wrong", systemImage: "exclamationmark.triangle")
        } description: {
            Text(message)
        } actions: {
            if let retryAction {
                Button("Retry") {
                    Task { await retryAction() }
                }
                .buttonStyle(.bordered)
            }
        }
    }
}

#Preview {
    ErrorView(message: "Could not connect to server") {
        // retry
    }
}
