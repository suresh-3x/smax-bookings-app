import Foundation

extension String {
    var isValidURL: Bool {
        let normalized = self.normalizedURL
        guard let url = URL(string: normalized),
              let scheme = url.scheme else { return false }
        return ["http", "https"].contains(scheme.lowercased()) && url.host != nil
    }

    var isValidCalAPIKey: Bool {
        hasPrefix("cal_") && count > 4
    }

    var trimmed: String {
        trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var normalizedURL: String {
        var result = trimmed
        // Auto-add http:// if no scheme is present
        if !result.isEmpty && !result.contains("://") {
            result = "http://" + result
        }
        if result.hasSuffix("/") {
            result = String(result.dropLast())
        }
        return result
    }
}
