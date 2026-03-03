import Foundation

extension Date {
    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let isoFormatterNoFrac: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()

    static func fromISO(_ isoString: String) -> Date? {
        isoFormatter.date(from: isoString) ?? isoFormatterNoFrac.date(from: isoString)
    }

    var shortDateString: String {
        formatted(date: .abbreviated, time: .omitted)
    }

    var timeString: String {
        formatted(date: .omitted, time: .shortened)
    }

    var dateTimeString: String {
        formatted(date: .abbreviated, time: .shortened)
    }

    var relativeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: .now)
    }

    var isToday: Bool { Calendar.current.isDateInToday(self) }
    var isTomorrow: Bool { Calendar.current.isDateInTomorrow(self) }
    var isPast: Bool { self < Date.now }

    var friendlyDateString: String {
        if isToday { return "Today" }
        if isTomorrow { return "Tomorrow" }
        return shortDateString
    }

    func toISO() -> String {
        Date.isoFormatterNoFrac.string(from: self)
    }
}

extension String {
    var formattedAsDateTime: String {
        Date.fromISO(self)?.dateTimeString ?? self
    }

    var formattedAsTime: String {
        Date.fromISO(self)?.timeString ?? self
    }

    var formattedAsDate: String {
        Date.fromISO(self)?.shortDateString ?? self
    }

    var friendlyDate: String {
        Date.fromISO(self)?.friendlyDateString ?? self
    }
}
