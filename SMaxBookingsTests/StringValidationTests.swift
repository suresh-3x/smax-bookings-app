import XCTest
@testable import SmaxBookings

final class StringValidationTests: XCTestCase {

    // MARK: - isValidURL

    func testValidHTTPSURL() {
        XCTAssertTrue("https://cal.example.com".isValidURL)
    }

    func testValidHTTPURL() {
        XCTAssertTrue("http://cal.example.com".isValidURL)
    }

    func testValidLocalhostWithPort() {
        XCTAssertTrue("http://localhost:3000".isValidURL)
    }

    func testLocalhostWithPortWithoutScheme() {
        // Should pass because normalizedURL auto-adds http://
        XCTAssertTrue("localhost:3000".isValidURL)
    }

    func testIPAddressWithPort() {
        XCTAssertTrue("http://192.168.1.5:3000".isValidURL)
    }

    func testIPAddressWithPortWithoutScheme() {
        XCTAssertTrue("192.168.1.5:3000".isValidURL)
    }

    func testEmptyStringIsNotValidURL() {
        XCTAssertFalse("".isValidURL)
    }

    func testRandomStringIsNotValidURL() {
        XCTAssertFalse("not a url".isValidURL)
    }

    func testURLWithPathIsValid() {
        XCTAssertTrue("https://cal.example.com/api".isValidURL)
    }

    // MARK: - normalizedURL

    func testNormalizedURLRemovesTrailingSlash() {
        XCTAssertEqual("https://example.com/".normalizedURL, "https://example.com")
    }

    func testNormalizedURLTrimsWhitespace() {
        XCTAssertEqual("  https://example.com  ".normalizedURL, "https://example.com")
    }

    func testNormalizedURLAddsHTTPScheme() {
        XCTAssertEqual("localhost:3000".normalizedURL, "http://localhost:3000")
    }

    func testNormalizedURLPreservesHTTPS() {
        XCTAssertEqual("https://cal.example.com".normalizedURL, "https://cal.example.com")
    }

    func testNormalizedURLPreservesHTTP() {
        XCTAssertEqual("http://cal.example.com".normalizedURL, "http://cal.example.com")
    }

    func testNormalizedURLAddsSchemeToIPAddress() {
        XCTAssertEqual("192.168.1.5:3000".normalizedURL, "http://192.168.1.5:3000")
    }

    func testNormalizedURLEmptyString() {
        XCTAssertEqual("".normalizedURL, "")
    }

    // MARK: - isValidCalAPIKey

    func testValidAPIKey() {
        XCTAssertTrue("cal_live_abc123".isValidCalAPIKey)
    }

    func testAPIKeyTooShort() {
        XCTAssertFalse("cal_".isValidCalAPIKey)
    }

    func testAPIKeyWrongPrefix() {
        XCTAssertFalse("key_live_abc".isValidCalAPIKey)
    }

    func testEmptyAPIKey() {
        XCTAssertFalse("".isValidCalAPIKey)
    }

    // MARK: - trimmed

    func testTrimmedRemovesWhitespace() {
        XCTAssertEqual("  hello  ".trimmed, "hello")
    }

    func testTrimmedRemovesNewlines() {
        XCTAssertEqual("\nhello\n".trimmed, "hello")
    }
}
