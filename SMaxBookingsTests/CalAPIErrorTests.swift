import XCTest
@testable import SmaxBookings

final class CalAPIErrorTests: XCTestCase {

    func testNotConfiguredDescription() {
        let error = CalAPIError.notConfigured
        XCTAssertTrue(error.localizedDescription.contains("not configured"))
    }

    func testInvalidURLDescription() {
        let error = CalAPIError.invalidURL
        XCTAssertTrue(error.localizedDescription.contains("Invalid server URL"))
    }

    func testInvalidResponseDescription() {
        let error = CalAPIError.invalidResponse
        XCTAssertTrue(error.localizedDescription.contains("invalid response"))
    }

    func testHTTPErrorDescription() {
        let error = CalAPIError.httpError(statusCode: 404, message: "Not Found")
        XCTAssertTrue(error.localizedDescription.contains("404"))
        XCTAssertTrue(error.localizedDescription.contains("Not Found"))
    }

    func testHTTPErrorDescriptionNilMessage() {
        let error = CalAPIError.httpError(statusCode: 500, message: nil)
        XCTAssertTrue(error.localizedDescription.contains("500"))
        XCTAssertTrue(error.localizedDescription.contains("Unknown error"))
    }

    func testAPIErrorDescription() {
        let error = CalAPIError.apiError(code: "ERR_001", message: "Something failed")
        XCTAssertEqual(error.localizedDescription, "Something failed")
    }

    func testAPIErrorDescriptionNilMessage() {
        let error = CalAPIError.apiError(code: nil, message: nil)
        XCTAssertEqual(error.localizedDescription, "An API error occurred.")
    }

    func testDecodingErrorDescription() {
        let error = CalAPIError.decodingError("Missing key")
        XCTAssertTrue(error.localizedDescription.contains("Missing key"))
    }

    func testNetworkErrorDescription() {
        let error = CalAPIError.networkError("Connection refused")
        XCTAssertTrue(error.localizedDescription.contains("Connection refused"))
    }

    func testEquality() {
        let a = CalAPIError.notConfigured
        let b = CalAPIError.notConfigured
        XCTAssertEqual(a, b)
    }

    func testInequality() {
        let a = CalAPIError.notConfigured
        let b = CalAPIError.invalidURL
        XCTAssertNotEqual(a, b)
    }
}
