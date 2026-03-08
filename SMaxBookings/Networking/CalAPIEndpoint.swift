import Foundation

enum CalAPIEndpoint {
    // User
    case me

    // Bookings
    case listBookings(status: String?, take: Int?, skip: Int?)
    case getBooking(uid: String)
    case cancelBooking(uid: String, reason: String?)
    case confirmBooking(uid: String)
    case declineBooking(uid: String, reason: String)
    case rescheduleBooking(uid: String, start: String, reason: String?)

    // Event Types
    case listEventTypes
    case getEventType(id: Int)
    case createEventType(body: CreateEventTypeRequest)
    case updateEventType(id: Int, body: UpdateEventTypeRequest)
    case deleteEventType(id: Int)

    // Schedules
    case listSchedules
    case getSchedule(id: Int)
    case createSchedule(body: CreateScheduleRequest)
    case updateSchedule(id: Int, body: UpdateScheduleRequest)
    case deleteSchedule(id: Int)

    // Teams
    case listTeams(orgId: Int)
    case getTeam(orgId: Int, teamId: Int)
    case listOrgMembers(orgId: Int)

    // Calendars
    case listCalendars
    case busyTimes(dateFrom: String, dateTo: String, timeZone: String)

    // Workflows
    case listWorkflows
    case getWorkflow(id: Int)
    case createWorkflow(body: CreateWorkflowRequest)
    case updateWorkflow(id: Int, body: UpdateWorkflowRequest)
    case deleteWorkflow(id: Int)

    // Webhooks
    case listWebhooks
    case getWebhook(id: String)
    case createWebhook(body: CreateWebhookRequest)
    case updateWebhook(id: String, body: UpdateWebhookRequest)
    case deleteWebhook(id: String)

    // Out of Office
    case listOutOfOffice
    case createOutOfOffice(body: CreateOutOfOfficeRequest)
    case deleteOutOfOffice(id: Int)

    // Slots
    case getSlots(eventTypeId: Int, startTime: String, endTime: String, timeZone: String)

    // MARK: - Path

    var path: String {
        switch self {
        case .me:
            return "/v2/me"
        case .listBookings:
            return "/v2/bookings"
        case .getBooking(let uid):
            return "/v2/bookings/\(uid)"
        case .cancelBooking(let uid, _):
            return "/v2/bookings/\(uid)/cancel"
        case .confirmBooking(let uid):
            return "/v2/bookings/\(uid)/confirm"
        case .declineBooking(let uid, _):
            return "/v2/bookings/\(uid)/decline"
        case .rescheduleBooking(let uid, _, _):
            return "/v2/bookings/\(uid)/reschedule"
        case .listEventTypes:
            return "/v2/event-types"
        case .getEventType(let id):
            return "/v2/event-types/\(id)"
        case .createEventType:
            return "/v2/event-types"
        case .updateEventType(let id, _):
            return "/v2/event-types/\(id)"
        case .deleteEventType(let id):
            return "/v2/event-types/\(id)"
        case .listSchedules:
            return "/v2/schedules"
        case .getSchedule(let id):
            return "/v2/schedules/\(id)"
        case .createSchedule:
            return "/v2/schedules"
        case .updateSchedule(let id, _):
            return "/v2/schedules/\(id)"
        case .deleteSchedule(let id):
            return "/v2/schedules/\(id)"
        case .listTeams(let orgId):
            return "/v2/organizations/\(orgId)/teams"
        case .getTeam(let orgId, let teamId):
            return "/v2/organizations/\(orgId)/teams/\(teamId)"
        case .listOrgMembers(let orgId):
            return "/v2/organizations/\(orgId)/memberships"
        case .listCalendars:
            return "/v2/calendars"
        case .busyTimes:
            return "/v2/calendars/busy-times"
        case .listWorkflows:
            return "/v2/workflows"
        case .getWorkflow(let id):
            return "/v2/workflows/\(id)"
        case .createWorkflow:
            return "/v2/workflows"
        case .updateWorkflow(let id, _):
            return "/v2/workflows/\(id)"
        case .deleteWorkflow(let id):
            return "/v2/workflows/\(id)"
        case .listWebhooks:
            return "/v2/webhooks"
        case .getWebhook(let id):
            return "/v2/webhooks/\(id)"
        case .createWebhook:
            return "/v2/webhooks"
        case .updateWebhook(let id, _):
            return "/v2/webhooks/\(id)"
        case .deleteWebhook(let id):
            return "/v2/webhooks/\(id)"
        case .listOutOfOffice:
            return "/v2/out-of-office"
        case .createOutOfOffice:
            return "/v2/out-of-office"
        case .deleteOutOfOffice(let id):
            return "/v2/out-of-office/\(id)"
        case .getSlots:
            return "/v2/slots"
        }
    }

    // MARK: - HTTP Method

    var method: HTTPMethod {
        switch self {
        case .me, .listBookings, .getBooking, .listEventTypes, .getEventType,
             .listSchedules, .getSchedule, .listTeams, .getTeam, .listOrgMembers,
             .listCalendars, .busyTimes,
             .listWorkflows, .getWorkflow,
             .listWebhooks, .getWebhook,
             .listOutOfOffice,
             .getSlots:
            return .get
        case .cancelBooking, .confirmBooking, .declineBooking, .rescheduleBooking,
             .createEventType, .createSchedule,
             .createWorkflow, .createWebhook, .createOutOfOffice:
            return .post
        case .updateEventType, .updateSchedule, .updateWorkflow, .updateWebhook:
            return .patch
        case .deleteEventType, .deleteSchedule, .deleteWorkflow, .deleteWebhook, .deleteOutOfOffice:
            return .delete
        }
    }

    // MARK: - API Version Header

    var apiVersion: String {
        switch self {
        case .listEventTypes, .getEventType, .createEventType, .updateEventType, .deleteEventType:
            return Constants.APIVersion.eventTypes
        case .listSchedules, .getSchedule, .createSchedule, .updateSchedule, .deleteSchedule:
            return Constants.APIVersion.schedules
        default:
            return Constants.APIVersion.default
        }
    }

    // MARK: - Query Items

    var queryItems: [URLQueryItem]? {
        switch self {
        case .listBookings(let status, let take, let skip):
            var items: [URLQueryItem] = []
            if let status { items.append(URLQueryItem(name: "status", value: status)) }
            if let take { items.append(URLQueryItem(name: "take", value: String(take))) }
            if let skip { items.append(URLQueryItem(name: "skip", value: String(skip))) }
            return items.isEmpty ? nil : items
        case .busyTimes(let dateFrom, let dateTo, let timeZone):
            return [
                URLQueryItem(name: "dateFrom", value: dateFrom),
                URLQueryItem(name: "dateTo", value: dateTo),
                URLQueryItem(name: "timeZone", value: timeZone)
            ]
        case .getSlots(let eventTypeId, let startTime, let endTime, let timeZone):
            return [
                URLQueryItem(name: "eventTypeId", value: String(eventTypeId)),
                URLQueryItem(name: "startTime", value: startTime),
                URLQueryItem(name: "endTime", value: endTime),
                URLQueryItem(name: "timeZone", value: timeZone)
            ]
        default:
            return nil
        }
    }

    // MARK: - Body

    func body() throws -> Data? {
        let encoder = JSONEncoder()
        switch self {
        case .cancelBooking(_, let reason):
            if let reason {
                return try encoder.encode(["reason": reason])
            }
            return nil
        case .declineBooking(_, let reason):
            return try encoder.encode(["reason": reason])
        case .rescheduleBooking(_, let start, let reason):
            var dict: [String: String] = ["start": start]
            if let reason { dict["reschedulingReason"] = reason }
            return try encoder.encode(dict)
        case .confirmBooking:
            return nil
        case .createEventType(let body):
            return try encoder.encode(body)
        case .updateEventType(_, let body):
            return try encoder.encode(body)
        case .createSchedule(let body):
            return try encoder.encode(body)
        case .updateSchedule(_, let body):
            return try encoder.encode(body)
        case .createWorkflow(let body):
            return try encoder.encode(body)
        case .updateWorkflow(_, let body):
            return try encoder.encode(body)
        case .createWebhook(let body):
            return try encoder.encode(body)
        case .updateWebhook(_, let body):
            return try encoder.encode(body)
        case .createOutOfOffice(let body):
            return try encoder.encode(body)
        default:
            return nil
        }
    }
}
