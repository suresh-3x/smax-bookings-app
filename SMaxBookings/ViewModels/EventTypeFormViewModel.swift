import Foundation
import SwiftUI

@MainActor
final class EventTypeFormViewModel: ObservableObject {
    @Published var title = ""
    @Published var slug = ""
    @Published var lengthInMinutes = 30
    @Published var description = ""
    @Published var hidden = false
    @Published var disableGuests = false
    @Published var scheduleId: Int?
    @Published var slotInterval: Int?
    @Published var minimumBookingNotice: Int?
    @Published var beforeEventBuffer = 0
    @Published var afterEventBuffer = 0

    @Published var isSaving = false
    @Published var error: String?
    @Published var didSaveSuccessfully = false

    let editingEventType: EventType?
    private let service: EventTypesService

    var isEditing: Bool { editingEventType != nil }

    var isValid: Bool {
        !title.trimmed.isEmpty && !slug.trimmed.isEmpty && lengthInMinutes > 0
    }

    static let durationOptions = [15, 20, 25, 30, 45, 60, 90, 120]

    init(eventType: EventType? = nil, service: EventTypesService) {
        self.editingEventType = eventType
        self.service = service

        if let et = eventType {
            self.title = et.title
            self.slug = et.slug
            self.lengthInMinutes = et.lengthInMinutes ?? 30
            self.description = et.description ?? ""
            self.hidden = et.hidden ?? false
            self.disableGuests = et.disableGuests ?? false
            self.scheduleId = et.scheduleId
            self.slotInterval = et.slotInterval
            self.minimumBookingNotice = et.minimumBookingNotice
            self.beforeEventBuffer = et.beforeEventBuffer ?? 0
            self.afterEventBuffer = et.afterEventBuffer ?? 0
        }
    }

    func generateSlug() {
        slug = title.lowercased()
            .replacingOccurrences(of: " ", with: "-")
            .replacingOccurrences(of: "[^a-z0-9-]", with: "", options: .regularExpression)
    }

    func save() async {
        guard isValid else {
            error = "Please fill in all required fields."
            return
        }

        isSaving = true
        error = nil

        do {
            if let existing = editingEventType {
                let request = UpdateEventTypeRequest(
                    title: title.trimmed,
                    slug: slug.trimmed,
                    lengthInMinutes: lengthInMinutes,
                    description: description.trimmed.isEmpty ? nil : description.trimmed,
                    scheduleId: scheduleId,
                    hidden: hidden,
                    slotInterval: slotInterval,
                    minimumBookingNotice: minimumBookingNotice,
                    beforeEventBuffer: beforeEventBuffer,
                    afterEventBuffer: afterEventBuffer,
                    disableGuests: disableGuests
                )
                _ = try await service.updateEventType(id: existing.id, request)
            } else {
                let request = CreateEventTypeRequest(
                    title: title.trimmed,
                    slug: slug.trimmed,
                    lengthInMinutes: lengthInMinutes,
                    description: description.trimmed.isEmpty ? nil : description.trimmed,
                    scheduleId: scheduleId,
                    hidden: hidden,
                    slotInterval: slotInterval,
                    minimumBookingNotice: minimumBookingNotice,
                    beforeEventBuffer: beforeEventBuffer,
                    afterEventBuffer: afterEventBuffer,
                    disableGuests: disableGuests
                )
                _ = try await service.createEventType(request)
            }
            didSaveSuccessfully = true
        } catch {
            self.error = error.localizedDescription
        }

        isSaving = false
    }
}
