import Foundation

struct Workflow: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let name: String
    let trigger: String?
    let time: Int?
    let timeUnit: String?
    let isActiveOnAll: Bool?
    let steps: [WorkflowStep]?
    let activeOn: [WorkflowActiveOn]?
    let userId: Int?
    let teamId: Int?

    var triggerDisplayName: String {
        switch trigger?.uppercased() {
        case "BEFORE_EVENT": return "Before Event"
        case "AFTER_EVENT": return "After Event"
        case "NEW_EVENT": return "New Booking"
        case "RESCHEDULE_EVENT": return "Rescheduled"
        case "CANCEL_EVENT": return "Cancelled"
        case "AFTER_HOSTS_CAL_VIDEO_NO_SHOW": return "Host No-Show"
        case "AFTER_GUESTS_CAL_VIDEO_NO_SHOW": return "Guest No-Show"
        default: return trigger ?? "Unknown"
        }
    }

    var timeDescription: String {
        guard let time = time, let unit = timeUnit else { return "" }
        let unitLabel: String
        switch unit.uppercased() {
        case "MINUTE": unitLabel = time == 1 ? "minute" : "minutes"
        case "HOUR": unitLabel = time == 1 ? "hour" : "hours"
        case "DAY": unitLabel = time == 1 ? "day" : "days"
        default: unitLabel = unit.lowercased()
        }
        return "\(time) \(unitLabel)"
    }

    var stepCount: Int { steps?.count ?? 0 }
}

struct WorkflowStep: Codable, Identifiable, Sendable, Hashable {
    let id: Int
    let stepNumber: Int?
    let action: String?
    let template: String?
    let sendTo: String?
    let reminderBody: String?
    let emailSubject: String?
    let numberRequired: Bool?
    let includeCalendarEvent: Bool?

    var actionDisplayName: String {
        switch action?.uppercased() {
        case "EMAIL_HOST": return "Email Host"
        case "EMAIL_ATTENDEE": return "Email Attendee"
        case "EMAIL_ADDRESS": return "Email Address"
        case "SMS_ATTENDEE": return "SMS Attendee"
        case "SMS_NUMBER": return "SMS Number"
        case "WHATSAPP_ATTENDEE": return "WhatsApp Attendee"
        case "WHATSAPP_NUMBER": return "WhatsApp Number"
        default: return action ?? "Unknown"
        }
    }

    var templateDisplayName: String {
        switch template?.uppercased() {
        case "REMINDER": return "Reminder"
        case "CUSTOM": return "Custom"
        case "CANCELLED": return "Cancellation"
        case "RESCHEDULED": return "Rescheduled"
        case "COMPLETED": return "Completed"
        default: return template ?? "Default"
        }
    }
}

struct WorkflowActiveOn: Codable, Sendable, Hashable {
    let eventType: WorkflowEventType?
}

struct WorkflowEventType: Codable, Sendable, Hashable {
    let id: Int?
    let title: String?
    let slug: String?
}

// MARK: - Request Models

struct CreateWorkflowRequest: Encodable, Sendable {
    let name: String
    let trigger: String
    var time: Int?
    var timeUnit: String?
    var steps: [CreateWorkflowStepRequest]?
}

struct CreateWorkflowStepRequest: Encodable, Sendable {
    let action: String
    var template: String?
    var sendTo: String?
    var reminderBody: String?
    var emailSubject: String?
}

struct UpdateWorkflowRequest: Encodable, Sendable {
    var name: String?
    var trigger: String?
    var time: Int?
    var timeUnit: String?
}
