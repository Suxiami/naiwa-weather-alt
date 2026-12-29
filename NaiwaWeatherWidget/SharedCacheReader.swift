import Foundation

struct CachedWeatherData: Codable {
    let updatedAt: String?
    let timezone: String?
    let location: CachedLocation?
    let current: CachedCurrent?
    let hourly: [CachedHourly]?
    let daily: [CachedDaily]?
    let sourceStatus: [CachedSourceStatus]?
}

struct CachedLocation: Codable {
    let name: String
    let lat: Double?
    let lon: Double?
    let admin: String?
}

struct CachedSourceVote: Codable {
    let source: String
    let condition: String
    let temp: Double
    let agrees: Bool?
}

struct CachedSourceCondition: Codable {
    let source: String
    let condition: String
    let temp: Double
    let rainProb: Double?
}

struct CachedCurrent: Codable {
    let condition: String
    let temp: Double
    let feelsLike: Double
    let humidity: Double?
    let windKmh: Double?
    let votes: Int?
    let voteDetail: [CachedSourceVote]?
    let sources: [CachedSourceCondition]?
}

struct CachedHourly: Codable {
    let time: String
    let condition: String
    let temp: Double
    let feelsLike: Double?
    let humidity: Double?
    let windKmh: Double?
    let gustKmh: Double?
    let rainProb: Double?
    let airQuality: String?
    let uvIndex: Double?
    let votes: Int?
    let voteDetail: [CachedSourceVote]?
    let sources: [CachedSourceCondition]?
}

struct CachedDaily: Codable {
    let date: String
    let condition: String
    let tempHigh: Double
    let tempLow: Double
    let rainProb: Double?
    let windKmh: Double?
    let uvIndex: Double?
    let sunrise: String?
    let sunset: String?
    let moonPhase: String?
    let votes: Int?
    let voteDetail: [CachedSourceVote]?
    let sources: [CachedSourceCondition]?
}

struct CachedSourceStatus: Codable {
    let source: String
    let online: Bool
    let updatedAt: String?
    let note: String?
}

struct CacheSnapshot {
    let weather: CachedWeatherData
    let timestamp: Date
    let tempUnit: TempUnit
}

enum TempUnit: String {
    case celsius = "c"
    case fahrenheit = "f"

    var displayString: String {
        switch self {
        case .celsius: return "℃"
        case .fahrenheit: return "℉"
        }
    }

    func convert(_ celsius: Double) -> Double {
        switch self {
        case .celsius: return celsius
        case .fahrenheit: return celsius * 9.0 / 5.0 + 32.0
        }
    }
}

enum SharedCacheReader {

    static let appGroupIdentifier = "group.com.suxiami.naiwaweather"

    private static let keyWeatherJSON = "cache.weatherJSON"
    private static let keyWeatherTimestamp = "cache.weatherTimestamp"
    private static let keyTempUnit = "settings.tempUnit"

    static let cacheExpirationInterval: TimeInterval = 3600

    private static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupIdentifier)
    }

    static func readTempUnit() -> TempUnit {
        guard let raw = sharedDefaults?.string(forKey: keyTempUnit) else { return .celsius }
        return TempUnit(rawValue: raw) ?? .celsius
    }

    static func readWeatherSnapshot() -> CacheSnapshot? {
        guard let defaults = sharedDefaults else { return nil }

        let timestampEpoch = defaults.double(forKey: keyWeatherTimestamp)
        guard timestampEpoch > 0 else { return nil }
        let timestamp = Date(timeIntervalSince1970: timestampEpoch)

        guard Date().timeIntervalSince(timestamp) <= cacheExpirationInterval else { return nil }

        guard let data = defaults.data(forKey: keyWeatherJSON) else { return nil }

        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .useDefaultKeys
        guard let weather = try? decoder.decode(CachedWeatherData.self, from: data) else { return nil }

        return CacheSnapshot(
            weather: weather,
            timestamp: timestamp,
            tempUnit: readTempUnit()
        )
    }

    static func isNight(weather: CachedWeatherData, at date: Date) -> Bool {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)

        if let today = weather.daily?.first,
           let sunrise = today.sunrise, let sunset = today.sunset,
           let sunriseDate = parseTime(sunrise, reference: date),
           let sunsetDate = parseTime(sunset, reference: date) {
            return date < sunriseDate || date > sunsetDate
        }

        return hour < 6 || hour >= 19
    }

    private static func parseTime(_ string: String, reference: Date) -> Date? {
        let calendar = Calendar.current
        let components = string.split(separator: ":")
        guard components.count >= 2,
              let hour = Int(components[0]),
              let minute = Int(components[1]) else {
            return nil
        }
        return calendar.date(bySettingHour: hour, minute: minute, second: 0, of: reference)
    }
}
