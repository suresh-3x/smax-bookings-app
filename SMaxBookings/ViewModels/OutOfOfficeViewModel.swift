import Foundation
import SwiftUI

@MainActor
final class OutOfOfficeViewModel: ObservableObject {
    @Published var entries: [OutOfOfficeEntry] = []
    @Published var isLoading = false
    @Published var error: CalAPIError?

    @Published var showCreateSheet = false
    @Published var newStartDate = Date()
    @Published var newEndDate = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
    @Published var newNotes = ""
    @Published var isCreating = false
    @Published var createError: String?

    private let service: OutOfOfficeService

    init(service: OutOfOfficeService) {
        self.service = service
    }

    var activeEntries: [OutOfOfficeEntry] {
        entries.filter { $0.isActive }
    }

    var futureEntries: [OutOfOfficeEntry] {
        entries.filter { $0.isFuture }
    }

    var pastEntries: [OutOfOfficeEntry] {
        entries.filter { !$0.isActive && !$0.isFuture }
    }

    func loadEntries() async {
        isLoading = true
        error = nil
        do {
            entries = try await service.fetchEntries()
        } catch let err as CalAPIError {
            error = err
        } catch {
            self.error = .networkError(error.localizedDescription)
        }
        isLoading = false
    }

    func createEntry() async {
        isCreating = true
        createError = nil
        do {
            let request = CreateOutOfOfficeRequest(
                start: newStartDate.toISO(),
                end: newEndDate.toISO(),
                notes: newNotes.trimmed.isEmpty ? nil : newNotes.trimmed
            )
            let entry = try await service.createEntry(request)
            entries.append(entry)
            showCreateSheet = false
            newNotes = ""
        } catch {
            createError = error.localizedDescription
        }
        isCreating = false
    }

    func deleteEntry(_ entry: OutOfOfficeEntry) async {
        do {
            try await service.deleteEntry(id: entry.id)
            entries.removeAll { $0.id == entry.id }
        } catch {
            self.error = error as? CalAPIError ?? .networkError(error.localizedDescription)
        }
    }

    func refresh() async {
        await loadEntries()
    }
}
