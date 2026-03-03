import Foundation

enum CalAPIError: LocalizedError, Equatable {
    case notConfigured
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int, message: String?)
    case apiError(code: String?, message: String?)
    case decodingError(String)
    case networkError(String)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Server not configured. Please set up your Cal.com server URL and API key in Settings."
        case .invalidURL:
            return "Invalid server URL. Please check your server configuration."
        case .invalidResponse:
            return "Received an invalid response from the server."
        case .httpError(let code, let msg):
            return "Server error (\(code)): \(msg ?? "Unknown error")"
        case .apiError(_, let msg):
            return msg ?? "An API error occurred."
        case .decodingError(let detail):
            return "Failed to parse server response: \(detail)"
        case .networkError(let detail):
            return "Network error: \(detail)"
        }
    }

    static func == (lhs: CalAPIError, rhs: CalAPIError) -> Bool {
        lhs.localizedDescription == rhs.localizedDescription
    }
}
