import XCTest
@testable import SmaxBookings

final class CalAPIEndpointTests: XCTestCase {

    // MARK: - Paths

    func testMeEndpointPath() {
        XCTAssertEqual(CalAPIEndpoint.me.path, "/v2/me")
    }

    func testListBookingsPath() {
        XCTAssertEqual(CalAPIEndpoint.listBookings(status: nil, take: nil, skip: nil).path, "/v2/bookings")
    }

    func testGetBookingPath() {
        XCTAssertEqual(CalAPIEndpoint.getBooking(uid: "abc-123").path, "/v2/bookings/abc-123")
    }

    func testCancelBookingPath() {
        XCTAssertEqual(CalAPIEndpoint.cancelBooking(uid: "abc-123", reason: nil).path, "/v2/bookings/abc-123/cancel")
    }

    func testConfirmBookingPath() {
        XCTAssertEqual(CalAPIEndpoint.confirmBooking(uid: "abc-123").path, "/v2/bookings/abc-123/confirm")
    }

    func testDeclineBookingPath() {
        XCTAssertEqual(CalAPIEndpoint.declineBooking(uid: "abc-123", reason: "busy").path, "/v2/bookings/abc-123/decline")
    }

    func testRescheduleBookingPath() {
        XCTAssertEqual(CalAPIEndpoint.rescheduleBooking(uid: "abc-123", start: "2024-03-20T10:00:00Z", reason: nil).path, "/v2/bookings/abc-123/reschedule")
    }

    func testListEventTypesPath() {
        XCTAssertEqual(CalAPIEndpoint.listEventTypes.path, "/v2/event-types")
    }

    func testGetEventTypePath() {
        XCTAssertEqual(CalAPIEndpoint.getEventType(id: 42).path, "/v2/event-types/42")
    }

    func testListSchedulesPath() {
        XCTAssertEqual(CalAPIEndpoint.listSchedules.path, "/v2/schedules")
    }

    func testGetSchedulePath() {
        XCTAssertEqual(CalAPIEndpoint.getSchedule(id: 5).path, "/v2/schedules/5")
    }

    func testListTeamsPath() {
        XCTAssertEqual(CalAPIEndpoint.listTeams(orgId: 1).path, "/v2/organizations/1/teams")
    }

    func testGetTeamPath() {
        XCTAssertEqual(CalAPIEndpoint.getTeam(orgId: 1, teamId: 3).path, "/v2/organizations/1/teams/3")
    }

    func testListCalendarsPath() {
        XCTAssertEqual(CalAPIEndpoint.listCalendars.path, "/v2/calendars")
    }

    func testBusyTimesPath() {
        XCTAssertEqual(CalAPIEndpoint.busyTimes(dateFrom: "2024-03-15", dateTo: "2024-03-22", timeZone: "UTC").path, "/v2/calendars/busy-times")
    }

    // MARK: - HTTP Methods

    func testMeUsesGET() {
        XCTAssertEqual(CalAPIEndpoint.me.method, .get)
    }

    func testListBookingsUsesGET() {
        XCTAssertEqual(CalAPIEndpoint.listBookings(status: nil, take: nil, skip: nil).method, .get)
    }

    func testCancelBookingUsesPOST() {
        XCTAssertEqual(CalAPIEndpoint.cancelBooking(uid: "abc", reason: nil).method, .post)
    }

    func testConfirmBookingUsesPOST() {
        XCTAssertEqual(CalAPIEndpoint.confirmBooking(uid: "abc").method, .post)
    }

    func testCreateEventTypeUsesPOST() {
        let req = CreateEventTypeRequest(title: "Test", slug: "test", lengthInMinutes: 30)
        XCTAssertEqual(CalAPIEndpoint.createEventType(body: req).method, .post)
    }

    func testUpdateEventTypeUsesPATCH() {
        let req = UpdateEventTypeRequest(title: "Updated")
        XCTAssertEqual(CalAPIEndpoint.updateEventType(id: 1, body: req).method, .patch)
    }

    func testDeleteEventTypeUsesDELETE() {
        XCTAssertEqual(CalAPIEndpoint.deleteEventType(id: 1).method, .delete)
    }

    // MARK: - Query Items

    func testListBookingsQueryItems() {
        let endpoint = CalAPIEndpoint.listBookings(status: "upcoming", take: 10, skip: 5)
        let items = endpoint.queryItems!
        XCTAssertEqual(items.count, 3)
        XCTAssertTrue(items.contains { $0.name == "status" && $0.value == "upcoming" })
        XCTAssertTrue(items.contains { $0.name == "take" && $0.value == "10" })
        XCTAssertTrue(items.contains { $0.name == "skip" && $0.value == "5" })
    }

    func testListBookingsNoQueryItemsWhenNil() {
        let endpoint = CalAPIEndpoint.listBookings(status: nil, take: nil, skip: nil)
        XCTAssertNil(endpoint.queryItems)
    }

    func testBusyTimesQueryItems() {
        let endpoint = CalAPIEndpoint.busyTimes(dateFrom: "2024-03-15", dateTo: "2024-03-22", timeZone: "UTC")
        let items = endpoint.queryItems!
        XCTAssertEqual(items.count, 3)
        XCTAssertTrue(items.contains { $0.name == "dateFrom" && $0.value == "2024-03-15" })
    }

    func testMeHasNoQueryItems() {
        XCTAssertNil(CalAPIEndpoint.me.queryItems)
    }

    // MARK: - API Version

    func testEventTypesUseEventTypesVersion() {
        XCTAssertEqual(CalAPIEndpoint.listEventTypes.apiVersion, Constants.APIVersion.eventTypes)
    }

    func testSchedulesUseSchedulesVersion() {
        XCTAssertEqual(CalAPIEndpoint.listSchedules.apiVersion, Constants.APIVersion.schedules)
    }

    func testBookingsUseDefaultVersion() {
        XCTAssertEqual(CalAPIEndpoint.listBookings(status: nil, take: nil, skip: nil).apiVersion, Constants.APIVersion.default)
    }

    func testMeUsesDefaultVersion() {
        XCTAssertEqual(CalAPIEndpoint.me.apiVersion, Constants.APIVersion.default)
    }

    // MARK: - Body Encoding

    func testCancelBookingBodyWithReason() throws {
        let endpoint = CalAPIEndpoint.cancelBooking(uid: "abc", reason: "Too busy")
        let body = try endpoint.body()
        XCTAssertNotNil(body)
        let decoded = try JSONDecoder().decode([String: String].self, from: body!)
        XCTAssertEqual(decoded["reason"], "Too busy")
    }

    func testCancelBookingBodyWithoutReason() throws {
        let endpoint = CalAPIEndpoint.cancelBooking(uid: "abc", reason: nil)
        let body = try endpoint.body()
        XCTAssertNil(body)
    }

    func testMeHasNoBody() throws {
        let body = try CalAPIEndpoint.me.body()
        XCTAssertNil(body)
    }

    func testCreateEventTypeHasBody() throws {
        let req = CreateEventTypeRequest(title: "Test", slug: "test", lengthInMinutes: 30)
        let endpoint = CalAPIEndpoint.createEventType(body: req)
        let body = try endpoint.body()
        XCTAssertNotNil(body)
    }
}
