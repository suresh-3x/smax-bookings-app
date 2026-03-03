import Foundation
import SwiftUI

@MainActor
final class ScheduleFormViewModel: ObservableObject {
    @Published var name = ""
    @Published var timeZone = TimeZone.current.identifier
    @Published var isDefault = false
    @Published var slots: [EditableSlot] = [EditableSlot.defaultSlot()]
    @Published var isSaving = false
    @Published var error: String?
    @Published var didSaveSuccessfully = false

    let editingSchedule: Schedule?
    private let service: SchedulesService

    var isEditing: Bool { editingSchedule != nil }
    var isValid: Bool { !name.trimmed.isEmpty }

    struct EditableSlot: Identifiable {
        let id = UUID()
        var monday = true
        var tuesday = true
        var wednesday = true
        var thursday = true
        var friday = true
        var saturday = false
        var sunday = false
        var startTime = Calendar.current.date(from: DateComponents(hour: 9, minute: 0)) ?? Date()
        var endTime = Calendar.current.date(from: DateComponents(hour: 17, minute: 0)) ?? Date()

        static func defaultSlot() -> EditableSlot { EditableSlot() }

        var activeDays: [String] {
            var days: [String] = []
            if monday { days.append("Monday") }
            if tuesday { days.append("Tuesday") }
            if wednesday { days.append("Wednesday") }
            if thursday { days.append("Thursday") }
            if friday { days.append("Friday") }
            if saturday { days.append("Saturday") }
            if sunday { days.append("Sunday") }
            return days
        }

        var startTimeString: String {
            let fmt = DateFormatter()
            fmt.dateFormat = "HH:mm"
            return fmt.string(from: startTime)
        }

        var endTimeString: String {
            let fmt = DateFormatter()
            fmt.dateFormat = "HH:mm"
            return fmt.string(from: endTime)
        }
    }

    static let commonTimeZones: [String] = {
        let common = ["America/New_York", "America/Chicago", "America/Denver", "America/Los_Angeles",
                      "Europe/London", "Europe/Paris", "Europe/Berlin", "Asia/Tokyo",
                      "Asia/Shanghai", "Asia/Kolkata", "Australia/Sydney", "Pacific/Auckland"]
        return common + TimeZone.knownTimeZoneIdentifiers.filter { !common.contains($0) }.sorted()
    }()

    init(schedule: Schedule? = nil, service: SchedulesService) {
        self.editingSchedule = schedule
        self.service = service

        if let s = schedule {
            self.name = s.name
            self.timeZone = s.timeZone ?? TimeZone.current.identifier
            self.isDefault = s.isDefault ?? false

            if let avail = s.availability, !avail.isEmpty {
                self.slots = avail.map { slot in
                    var es = EditableSlot()
                    let days = Set(slot.days ?? [])
                    es.monday = days.contains("Monday")
                    es.tuesday = days.contains("Tuesday")
                    es.wednesday = days.contains("Wednesday")
                    es.thursday = days.contains("Thursday")
                    es.friday = days.contains("Friday")
                    es.saturday = days.contains("Saturday")
                    es.sunday = days.contains("Sunday")

                    let timeFmt = DateFormatter()
                    timeFmt.dateFormat = "HH:mm"
                    if let st = slot.startTime, let d = timeFmt.date(from: st) { es.startTime = d }
                    if let et = slot.endTime, let d = timeFmt.date(from: et) { es.endTime = d }
                    return es
                }
            }
        }
    }

    func addSlot() {
        slots.append(EditableSlot.defaultSlot())
    }

    func removeSlot(at offsets: IndexSet) {
        slots.remove(atOffsets: offsets)
    }

    func save() async {
        guard isValid else {
            error = "Please provide a schedule name."
            return
        }

        isSaving = true
        error = nil

        let availabilitySlots = slots.map { slot in
            AvailabilitySlotRequest(
                days: slot.activeDays,
                startTime: slot.startTimeString,
                endTime: slot.endTimeString
            )
        }

        do {
            if let existing = editingSchedule {
                let request = UpdateScheduleRequest(
                    name: name.trimmed,
                    timeZone: timeZone,
                    isDefault: isDefault,
                    availability: availabilitySlots
                )
                _ = try await service.updateSchedule(id: existing.id, request)
            } else {
                let request = CreateScheduleRequest(
                    name: name.trimmed,
                    timeZone: timeZone,
                    isDefault: isDefault,
                    availability: availabilitySlots
                )
                _ = try await service.createSchedule(request)
            }
            didSaveSuccessfully = true
        } catch {
            self.error = error.localizedDescription
        }

        isSaving = false
    }
}
