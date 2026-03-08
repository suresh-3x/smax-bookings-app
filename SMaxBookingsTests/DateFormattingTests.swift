import XCTest
@testable import SmaxBookings

final class DateFormattingTests: XCTestCase {

    // MARK: - fromISO

    func testParseISODateWithFractionalSeconds() {
        let date = Date.fromISO("2024-03-15T10:30:00.000Z")
        XCTAssertNotNil(date)
    }

    func testParseISODateWithoutFractionalSeconds() {
        let date = Date.fromISO("2024-03-15T10:30:00Z")
        XCTAssertNotNil(date)
    }

    func testParseInvalidISODate() {
        let date = Date.fromISO("not-a-date")
        XCTAssertNil(date)
    }

    func testParseEmptyString() {
        let date = Date.fromISO("")
        XCTAssertNil(date)
    }

    // MARK: - toISO

    func testToISOProducesValidString() {
        let date = Date.fromISO("2024-03-15T10:30:00Z")!
        let isoString = date.toISO()
        XCTAssertTrue(isoString.contains("2024-03-15"))
        XCTAssertTrue(isoString.hasSuffix("Z"))
    }

    // MARK: - Date properties

    func testIsTodayForCurrentDate() {
        XCTAssertTrue(Date.now.isToday)
    }

    func testIsTodayForYesterday() {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: .now)!
        XCTAssertFalse(yesterday.isToday)
    }

    func testIsTomorrowForTomorrow() {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: .now)!
        XCTAssertTrue(tomorrow.isTomorrow)
    }

    func testIsPastForYesterday() {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: .now)!
        XCTAssertTrue(yesterday.isPast)
    }

    func testIsPastForTomorrow() {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: .now)!
        XCTAssertFalse(tomorrow.isPast)
    }

    func testFriendlyDateStringToday() {
        XCTAssertEqual(Date.now.friendlyDateString, "Today")
    }

    func testFriendlyDateStringTomorrow() {
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: .now)!
        XCTAssertEqual(tomorrow.friendlyDateString, "Tomorrow")
    }

    // MARK: - String date formatting extensions

    func testFormattedAsDateTimeWithValidISO() {
        let result = "2024-03-15T10:30:00Z".formattedAsDateTime
        XCTAssertNotEqual(result, "2024-03-15T10:30:00Z") // Should be formatted
    }

    func testFormattedAsDateTimeWithInvalidString() {
        let result = "invalid".formattedAsDateTime
        XCTAssertEqual(result, "invalid") // Falls back to original
    }

    func testFriendlyDateWithInvalidString() {
        let result = "invalid".friendlyDate
        XCTAssertEqual(result, "invalid")
    }
}
