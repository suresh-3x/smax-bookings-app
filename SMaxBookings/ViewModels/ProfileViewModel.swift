import Foundation
import SwiftUI

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var user: User?
    @Published var isLoading = false
    @Published var error: CalAPIError?

    private let service: UserService

    init(service: UserService) {
        self.service = service
    }

    func loadProfile() async {
        isLoading = true
        error = nil
        do {
            user = try await service.fetchProfile()
        } catch let err as CalAPIError {
            error = err
            print(error!.localizedDescription)
        } catch {
            self.error = .networkError(error.localizedDescription)
            print(error.localizedDescription)
        }
        isLoading = false
    }
}
