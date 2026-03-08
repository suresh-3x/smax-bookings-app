import XCTest
@testable import SmaxBookings

final class ModelDecodingTests: XCTestCase {

    private let decoder = JSONDecoder()

    // MARK: - User Decoding

    func testDecodeUser() throws {
        let json = """
        {
            "id": 1,
            "username": "testuser",
            "email": "test@example.com",
            "name": "Test User",
            "timeZone": "America/New_York",
            "bio": "Hello",
            "timeFormat": 12,
            "weekStart": "Monday"
        }
        """.data(using: .utf8)!

        let user = try decoder.decode(User.self, from: json)
        XCTAssertEqual(user.id, 1)
        XCTAssertEqual(user.username, "testuser")
        XCTAssertEqual(user.email, "test@example.com")
        XCTAssertEqual(user.name, "Test User")
        XCTAssertEqual(user.displayName, "Test User")
        XCTAssertEqual(user.initials, "TU")
    }

    func testDecodeUserWithNullName() throws {
        let json = """
        {
            "id": 1,
            "username": "testuser",
            "email": "test@example.com",
            "name": null
        }
        """.data(using: .utf8)!

        let user = try decoder.decode(User.self, from: json)
        XCTAssertNil(user.name)
        XCTAssertEqual(user.displayName, "testuser")
    }

    func testDecodeUserDisplayNameFallsBackToEmail() throws {
        let json = """
        {
            "id": 1,
            "email": "test@example.com"
        }
        """.data(using: .utf8)!

        let user = try decoder.decode(User.self, from: json)
        XCTAssertEqual(user.displayName, "test@example.com")
    }

    func testUserInitialsWithSingleName() throws {
        let json = """
        {
            "id": 1,
            "email": "test@example.com",
            "name": "Alice"
        }
        """.data(using: .utf8)!

        let user = try decoder.decode(User.self, from: json)
        XCTAssertEqual(user.initials, "AL")
    }

    // MARK: - Booking Decoding

    func testDecodeBooking() throws {
        let json = """
        {
            "id": 42,
            "uid": "abc-123",
            "title": "Team Standup",
            "status": "accepted",
            "start": "2024-03-15T10:00:00.000Z",
            "end": "2024-03-15T10:30:00.000Z",
            "duration": 30,
            "attendees": [
                {"name": "Alice", "email": "alice@test.com", "timeZone": "UTC"}
            ]
        }
        """.data(using: .utf8)!

        let booking = try decoder.decode(Booking.self, from: json)
        XCTAssertEqual(booking.id, 42)
        XCTAssertEqual(booking.uid, "abc-123")
        XCTAssertEqual(booking.title, "Team Standup")
        XCTAssertEqual(booking.status, .accepted)
        XCTAssertEqual(booking.durationMinutes, 30)
        XCTAssertNotNil(booking.startDate)
        XCTAssertNotNil(booking.endDate)
        XCTAssertEqual(booking.attendeeNames, "Alice")
    }

    func testBookingDurationComputedFromDates() throws {
        let json = """
        {
            "id": 1,
            "uid": "test",
            "title": "Meeting",
            "status": "accepted",
            "start": "2024-03-15T10:00:00Z",
            "end": "2024-03-15T11:00:00Z"
        }
        """.data(using: .utf8)!

        let booking = try decoder.decode(Booking.self, from: json)
        XCTAssertEqual(booking.durationMinutes, 60)
    }

    func testBookingAttendeeNamesEmpty() throws {
        let json = """
        {
            "id": 1,
            "uid": "test",
            "title": "Meeting",
            "status": "pending",
            "start": "2024-03-15T10:00:00Z",
            "end": "2024-03-15T10:30:00Z",
            "attendees": []
        }
        """.data(using: .utf8)!

        let booking = try decoder.decode(Booking.self, from: json)
        XCTAssertEqual(booking.attendeeNames, "No attendees")
    }

    func testDecodeAllBookingStatuses() throws {
        let statuses = ["accepted", "pending", "cancelled", "rejected", "rescheduled"]
        for status in statuses {
            let json = """
            {
                "id": 1, "uid": "t", "title": "M", "status": "\(status)",
                "start": "2024-03-15T10:00:00Z", "end": "2024-03-15T10:30:00Z"
            }
            """.data(using: .utf8)!

            let booking = try decoder.decode(Booking.self, from: json)
            XCTAssertEqual(booking.status.rawValue, status)
        }
    }

    // MARK: - EventType Decoding

    func testDecodeEventType() throws {
        let json = """
        {
            "id": 10,
            "title": "30min Call",
            "slug": "30min",
            "lengthInMinutes": 30,
            "hidden": false
        }
        """.data(using: .utf8)!

        let eventType = try decoder.decode(EventType.self, from: json)
        XCTAssertEqual(eventType.id, 10)
        XCTAssertEqual(eventType.title, "30min Call")
        XCTAssertEqual(eventType.durationText, "30 min")
        XCTAssertTrue(eventType.isVisible)
    }

    func testEventTypeDurationTextHours() throws {
        let json = """
        {
            "id": 1, "title": "Workshop", "slug": "workshop", "lengthInMinutes": 90
        }
        """.data(using: .utf8)!

        let eventType = try decoder.decode(EventType.self, from: json)
        XCTAssertEqual(eventType.durationText, "1h 30m")
    }

    func testEventTypeDurationTextExactHour() throws {
        let json = """
        {
            "id": 1, "title": "Long", "slug": "long", "lengthInMinutes": 120
        }
        """.data(using: .utf8)!

        let eventType = try decoder.decode(EventType.self, from: json)
        XCTAssertEqual(eventType.durationText, "2h")
    }

    func testEventTypeHiddenIsNotVisible() throws {
        let json = """
        {
            "id": 1, "title": "Hidden", "slug": "hidden", "hidden": true
        }
        """.data(using: .utf8)!

        let eventType = try decoder.decode(EventType.self, from: json)
        XCTAssertFalse(eventType.isVisible)
    }

    func testEventTypeNilDuration() throws {
        let json = """
        {
            "id": 1, "title": "No Duration", "slug": "nd"
        }
        """.data(using: .utf8)!

        let eventType = try decoder.decode(EventType.self, from: json)
        XCTAssertEqual(eventType.durationText, "—")
    }

    // MARK: - Schedule Decoding

    func testDecodeSchedule() throws {
        let json = """
        {
            "id": 5,
            "name": "Work Hours",
            "timeZone": "America/New_York",
            "isDefault": true,
            "availability": [
                {"days": ["Monday","Tuesday","Wednesday","Thursday","Friday"], "startTime": "09:00", "endTime": "17:00"}
            ]
        }
        """.data(using: .utf8)!

        let schedule = try decoder.decode(Schedule.self, from: json)
        XCTAssertEqual(schedule.id, 5)
        XCTAssertEqual(schedule.name, "Work Hours")
        XCTAssertTrue(schedule.isDefault ?? false)
        XCTAssertTrue(schedule.availabilitySummary.contains("Mon–Fri"))
    }

    func testScheduleNoAvailability() throws {
        let json = """
        {
            "id": 1, "name": "Empty", "availability": []
        }
        """.data(using: .utf8)!

        let schedule = try decoder.decode(Schedule.self, from: json)
        XCTAssertEqual(schedule.availabilitySummary, "No availability set")
    }

    // MARK: - Team Decoding

    func testDecodeTeam() throws {
        let json = """
        {
            "id": 3,
            "name": "Engineering",
            "slug": "eng",
            "members": [
                {"id": 1, "name": "Alice", "email": "alice@test.com", "role": "OWNER", "accepted": true},
                {"id": 2, "name": "Bob", "email": "bob@test.com", "role": "MEMBER", "accepted": true}
            ]
        }
        """.data(using: .utf8)!

        let team = try decoder.decode(Team.self, from: json)
        XCTAssertEqual(team.id, 3)
        XCTAssertEqual(team.displayName, "Engineering")
        XCTAssertEqual(team.memberCount, 2)
    }

    func testTeamMemberRoleDisplay() throws {
        let json = """
        {"id": 1, "name": "Alice", "role": "OWNER"}
        """.data(using: .utf8)!

        let member = try decoder.decode(TeamMember.self, from: json)
        XCTAssertEqual(member.roleDisplayName, "Owner")
    }

    func testTeamDisplayNameFallback() throws {
        let json = """
        {"id": 1}
        """.data(using: .utf8)!

        let team = try decoder.decode(Team.self, from: json)
        XCTAssertEqual(team.displayName, "Unnamed Team")
    }

    // MARK: - APIResponse Decoding

    func testDecodeSuccessAPIResponse() throws {
        let json = """
        {
            "status": "success",
            "data": {"id": 1, "email": "test@example.com"}
        }
        """.data(using: .utf8)!

        let response = try decoder.decode(APIResponse<User>.self, from: json)
        XCTAssertEqual(response.status, "success")
        XCTAssertNotNil(response.data)
        XCTAssertEqual(response.data?.email, "test@example.com")
    }

    func testDecodeErrorAPIResponse() throws {
        let json = """
        {
            "status": "error",
            "error": {"code": "NOT_FOUND", "message": "Resource not found"}
        }
        """.data(using: .utf8)!

        let response = try decoder.decode(APIResponse<User>.self, from: json)
        XCTAssertEqual(response.status, "error")
        XCTAssertNil(response.data)
        XCTAssertEqual(response.error?.code, "NOT_FOUND")
        XCTAssertEqual(response.error?.message, "Resource not found")
    }

    // MARK: - AnyCodableValue

    func testAnyCodableString() throws {
        let json = "\"hello\"".data(using: .utf8)!
        let value = try decoder.decode(AnyCodableValue.self, from: json)
        XCTAssertEqual(value.stringValue, "hello")
    }

    func testAnyCodableInt() throws {
        let json = "42".data(using: .utf8)!
        let value = try decoder.decode(AnyCodableValue.self, from: json)
        XCTAssertEqual(value.intValue, 42)
    }

    func testAnyCodableBool() throws {
        let json = "true".data(using: .utf8)!
        let value = try decoder.decode(AnyCodableValue.self, from: json)
        XCTAssertEqual(value.boolValue, true)
    }

    func testAnyCodableNull() throws {
        let json = "null".data(using: .utf8)!
        let value = try decoder.decode(AnyCodableValue.self, from: json)
        XCTAssertNil(value.stringValue)
        XCTAssertNil(value.intValue)
        XCTAssertNil(value.boolValue)
    }
}
