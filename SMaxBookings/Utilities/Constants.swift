import Foundation

enum Constants {
    enum APIVersion {
        static let bookings = "2024-08-13"
        static let eventTypes = "2024-06-14"
        static let schedules = "2024-06-11"
        static let `default` = "2024-08-13"
    }

    enum Defaults {
        static let bookingsPageSize = 50
        static let dashboardBookingsLimit = 5
        static let requestTimeoutInterval: TimeInterval = 30
        static let resourceTimeoutInterval: TimeInterval = 60
    }

    enum Keychain {
        static let apiKeyAccount = "com.smax.calcom.apiKey"
    }

    enum UserDefaultsKeys {
        static let baseURL = "com.smax.calcom.baseURL"
    }
}
