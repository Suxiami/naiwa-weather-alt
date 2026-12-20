//
//  SharedCacheReader.swift
//  NaiwaWeatherWidget
//
//  从 App Group UserDefaults 读取主 App 写入的天气缓存与设置。
//  Widget 只读取本地缓存，不发起任何网络请求；源码中不出现接口地址或令牌字面量。
//
//  共享键名严格遵循契约第 4 节：
//  - cache.weatherJSON: Data（完整响应 JSON）
//  - cache.weatherTimestamp: Double（epoch 秒）
//  - settings.tempUnit: String（"c" / "f"）
//

import Foundation

// MARK: - 轻量解码模型（字段名与契约第 3 节一致；仅解码 Widget 所需字段，全部容错）

/// 与主 App WeatherData 对应的最小解码结构。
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

// MARK: - 缓存读取器

/// App Group 共享缓存读取结果。
struct CacheSnapshot {
    let weather: CachedWeatherData
    let timestamp: Date
    let tempUnit: TempUnit
}

/// 温度单位枚举，与契约 settings.tempUnit（"c" / "f"）对应。
enum TempUnit: String {
    case celsius = "c"
    case fahrenheit = "f"

    /// 展示用单位字符串。
    var displayString: String {
        switch self {
        case .celsius: return "℃"
        case .fahrenheit: return "℉"
        }
    }

    /// 将摄氏度原始值换算为当前单位下的温度。
    func convert(_ celsius: Double) -> Double {
        switch self {
        case .celsius: return celsius
        case .fahrenheit: return celsius * 9.0 / 5.0 + 32.0
        }
    }
}

enum SharedCacheReader {
    /// 契约第 1 节 App Group 标识。
    static let appGroupIdentifier = "group.com.suxiami.naiwaweather"

    // 契约第 4 节共享键名。
    private static let keyWeatherJSON = "cache.weatherJSON"
    private static let keyWeatherTimestamp = "cache.weatherTimestamp"
    private static let keyTempUnit = "settings.tempUnit"

    /// 缓存最大有效期（秒）；超过即视为过期，Widget 返回占位条目。
    static let cacheExpirationInterval: TimeInterval = 3600

    /// 读取共享 UserDefaults。
    private static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupIdentifier)
    }

    /// 读取温度单位设置；缺省为摄氏度。
    static func readTempUnit() -> TempUnit {
        guard let raw = sharedDefaults?.string(forKey: keyTempUnit) else { return .celsius }
        return TempUnit(rawValue: raw) ?? .celsius
    }

    /// 读取天气缓存；缓存缺失、解码失败或已过期时返回 nil。
    static func readWeatherSnapshot() -> CacheSnapshot? {
        guard let defaults = sharedDefaults else { return nil }

        // cache.weatherTimestamp：epoch 秒。
        let timestampEpoch = defaults.double(forKey: keyWeatherTimestamp)
        guard timestampEpoch > 0 else { return nil }
        let timestamp = Date(timeIntervalSince1970: timestampEpoch)

        // 过期判断：超过最大有效期则不使用旧缓存。
        guard Date().timeIntervalSince(timestamp) <= cacheExpirationInterval else { return nil }

        // cache.weatherJSON：完整响应 JSON Data。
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

    /// 依据当日日出日落与当前时刻判断是否夜间；缺信息时按小时粗略判断。
    static func isNight(weather: CachedWeatherData, at date: Date) -> Bool {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)

        if let today = weather.daily?.first,
           let sunrise = today.sunrise, let sunset = today.sunset,
           let sunriseDate = parseTime(sunrise, reference: date),
           let sunsetDate = parseTime(sunset, reference: date) {
            return date < sunriseDate || date > sunsetDate
        }

        // 兜底：19 点至次日 6 点视为夜间。
        return hour < 6 || hour >= 19
    }

    /// 解析 HH:mm（或 ISO 时间串）为当日 Date；解析失败返回 nil。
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
