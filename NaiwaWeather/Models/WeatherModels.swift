//
//  WeatherModels.swift
//  NaiwaWeather
//
//  全部天气数据模型，字段名与接口 JSON 完全一致；
//  全部 Codable，缺失字段使用默认值，解码容错。
//

import Foundation

// MARK: - 顶层天气数据

struct WeatherData: Codable, Identifiable, Equatable {
    var id: String { location.name }

    let updatedAt: String
    let timezone: String
    let location: Location
    let current: CurrentWeather
    let hourly: [HourlyItem]
    let daily: [DailyItem]
    let warnings: [Warning]
    let minutelySummary: MinutelySummary?
    let sourceStatus: [SourceStatus]

    enum CodingKeys: String, CodingKey {
        case updatedAt, timezone, location, current, hourly, daily
        case warnings, minutelySummary, sourceStatus
    }

    init(
        updatedAt: String,
        timezone: String,
        location: Location,
        current: CurrentWeather,
        hourly: [HourlyItem],
        daily: [DailyItem],
        warnings: [Warning],
        minutelySummary: MinutelySummary?,
        sourceStatus: [SourceStatus]
    ) {
        self.updatedAt = updatedAt
        self.timezone = timezone
        self.location = location
        self.current = current
        self.hourly = hourly
        self.daily = daily
        self.warnings = warnings
        self.minutelySummary = minutelySummary
        self.sourceStatus = sourceStatus
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        updatedAt = (try? c.decodeIfPresent(String.self, forKey: .updatedAt)) ?? ""
        timezone = (try? c.decodeIfPresent(String.self, forKey: .timezone)) ?? "Asia/Shanghai"
        location = (try? c.decodeIfPresent(Location.self, forKey: .location)) ?? Location(name: "未知城市", lat: nil, lon: nil, admin: nil)
        current = (try? c.decodeIfPresent(CurrentWeather.self, forKey: .current)) ?? CurrentWeather.empty
        hourly = (try? c.decodeIfPresent([HourlyItem].self, forKey: .hourly)) ?? []
        daily = (try? c.decodeIfPresent([DailyItem].self, forKey: .daily)) ?? []
        warnings = (try? c.decodeIfPresent([Warning].self, forKey: .warnings)) ?? []
        minutelySummary = try? c.decodeIfPresent(MinutelySummary.self, forKey: .minutelySummary)
        sourceStatus = (try? c.decodeIfPresent([SourceStatus].self, forKey: .sourceStatus)) ?? []
    }
}

// MARK: - 位置

struct Location: Codable, Equatable {
    let name: String
    let lat: Double?
    let lon: Double?
    let admin: String?
}

// MARK: - 单源投票 / 单源实况

struct SourceVote: Codable, Equatable {
    let source: String
    let condition: String
    let temp: Double
    let agrees: Bool?
}

struct SourceCondition: Codable, Equatable {
    let source: String
    let condition: String
    let temp: Double
    let rainProb: Double?
}

// MARK: - 当前天气

struct CurrentWeather: Codable, Equatable {
    let condition: String
    let temp: Double
    let feelsLike: Double
    let humidity: Double
    let windKmh: Double
    let votes: Int
    let voteDetail: [SourceVote]
    let sources: [SourceCondition]

    enum CodingKeys: String, CodingKey {
        case condition, temp, feelsLike, humidity, windKmh, votes, voteDetail, sources
    }

    static let empty = CurrentWeather(
        condition: "", temp: 0, feelsLike: 0, humidity: 0,
        windKmh: 0, votes: 0, voteDetail: [], sources: []
    )

    init(
        condition: String, temp: Double, feelsLike: Double, humidity: Double,
        windKmh: Double, votes: Int, voteDetail: [SourceVote], sources: [SourceCondition]
    ) {
        self.condition = condition
        self.temp = temp
        self.feelsLike = feelsLike
        self.humidity = humidity
        self.windKmh = windKmh
        self.votes = votes
        self.voteDetail = voteDetail
        self.sources = sources
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        condition = (try? c.decodeIfPresent(String.self, forKey: .condition)) ?? ""
        temp = (try? c.decodeIfPresent(Double.self, forKey: .temp)) ?? 0
        feelsLike = (try? c.decodeIfPresent(Double.self, forKey: .feelsLike)) ?? temp
        humidity = (try? c.decodeIfPresent(Double.self, forKey: .humidity)) ?? 0
        windKmh = (try? c.decodeIfPresent(Double.self, forKey: .windKmh)) ?? 0
        votes = (try? c.decodeIfPresent(Int.self, forKey: .votes)) ?? 0
        voteDetail = (try? c.decodeIfPresent([SourceVote].self, forKey: .voteDetail)) ?? []
        sources = (try? c.decodeIfPresent([SourceCondition].self, forKey: .sources)) ?? []
    }
}

// MARK: - 逐小时

struct HourlyItem: Codable, Equatable, Identifiable {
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
    let voteDetail: [SourceVote]?
    let sources: [SourceCondition]?

    var id: String { time }

    enum CodingKeys: String, CodingKey {
        case time, condition, temp, feelsLike, humidity, windKmh, gustKmh
        case rainProb, airQuality, uvIndex, votes, voteDetail, sources
    }

    init(
        time: String, condition: String, temp: Double, feelsLike: Double?,
        humidity: Double?, windKmh: Double?, gustKmh: Double?, rainProb: Double?,
        airQuality: String?, uvIndex: Double?, votes: Int?,
        voteDetail: [SourceVote]?, sources: [SourceCondition]?
    ) {
        self.time = time
        self.condition = condition
        self.temp = temp
        self.feelsLike = feelsLike
        self.humidity = humidity
        self.windKmh = windKmh
        self.gustKmh = gustKmh
        self.rainProb = rainProb
        self.airQuality = airQuality
        self.uvIndex = uvIndex
        self.votes = votes
        self.voteDetail = voteDetail
        self.sources = sources
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        time = (try? c.decodeIfPresent(String.self, forKey: .time)) ?? ""
        condition = (try? c.decodeIfPresent(String.self, forKey: .condition)) ?? ""
        temp = (try? c.decodeIfPresent(Double.self, forKey: .temp)) ?? 0
        feelsLike = try? c.decodeIfPresent(Double.self, forKey: .feelsLike)
        humidity = try? c.decodeIfPresent(Double.self, forKey: .humidity)
        windKmh = try? c.decodeIfPresent(Double.self, forKey: .windKmh)
        gustKmh = try? c.decodeIfPresent(Double.self, forKey: .gustKmh)
        rainProb = try? c.decodeIfPresent(Double.self, forKey: .rainProb)
        airQuality = try? c.decodeIfPresent(String.self, forKey: .airQuality)
        uvIndex = try? c.decodeIfPresent(Double.self, forKey: .uvIndex)
        votes = try? c.decodeIfPresent(Int.self, forKey: .votes)
        voteDetail = try? c.decodeIfPresent([SourceVote].self, forKey: .voteDetail)
        sources = try? c.decodeIfPresent([SourceCondition].self, forKey: .sources)
    }
}

// MARK: - 逐日

struct DailyItem: Codable, Equatable, Identifiable {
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
    let voteDetail: [SourceVote]?
    let sources: [SourceCondition]?

    var id: String { date }

    enum CodingKeys: String, CodingKey {
        case date, condition, tempHigh, tempLow, rainProb, windKmh, uvIndex
        case sunrise, sunset, moonPhase, votes, voteDetail, sources
    }

    init(
        date: String, condition: String, tempHigh: Double, tempLow: Double,
        rainProb: Double?, windKmh: Double?, uvIndex: Double?, sunrise: String?,
        sunset: String?, moonPhase: String?, votes: Int?,
        voteDetail: [SourceVote]?, sources: [SourceCondition]?
    ) {
        self.date = date
        self.condition = condition
        self.tempHigh = tempHigh
        self.tempLow = tempLow
        self.rainProb = rainProb
        self.windKmh = windKmh
        self.uvIndex = uvIndex
        self.sunrise = sunrise
        self.sunset = sunset
        self.moonPhase = moonPhase
        self.votes = votes
        self.voteDetail = voteDetail
        self.sources = sources
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        date = (try? c.decodeIfPresent(String.self, forKey: .date)) ?? ""
        condition = (try? c.decodeIfPresent(String.self, forKey: .condition)) ?? ""
        tempHigh = (try? c.decodeIfPresent(Double.self, forKey: .tempHigh)) ?? 0
        tempLow = (try? c.decodeIfPresent(Double.self, forKey: .tempLow)) ?? 0
        rainProb = try? c.decodeIfPresent(Double.self, forKey: .rainProb)
        windKmh = try? c.decodeIfPresent(Double.self, forKey: .windKmh)
        uvIndex = try? c.decodeIfPresent(Double.self, forKey: .uvIndex)
        sunrise = try? c.decodeIfPresent(String.self, forKey: .sunrise)
        sunset = try? c.decodeIfPresent(String.self, forKey: .sunset)
        moonPhase = try? c.decodeIfPresent(String.self, forKey: .moonPhase)
        votes = try? c.decodeIfPresent(Int.self, forKey: .votes)
        voteDetail = try? c.decodeIfPresent([SourceVote].self, forKey: .voteDetail)
        sources = try? c.decodeIfPresent([SourceCondition].self, forKey: .sources)
    }
}

// MARK: - 预警

struct Warning: Codable, Equatable, Identifiable {
    let level: String
    let title: String
    let description: String
    let start: String?
    let end: String?

    var id: String { title + (start ?? "") }
}

// MARK: - 分钟降水

struct MinutelySummary: Codable, Equatable {
    let summary: String?
    let bars: [MinuteBar]?
}

struct MinuteBar: Codable, Equatable, Identifiable {
    let label: String
    let precip: Double
    var id: String { label }
}

// MARK: - 数据源状态

struct SourceStatus: Codable, Equatable, Identifiable {
    let source: String
    let online: Bool
    let updatedAt: String?
    let note: String?

    var id: String { source }
}

// MARK: - 收藏城市（本地持久化结构：name, lat, lon, admin）

struct SavedCity: Codable, Equatable, Identifiable, Hashable {
    let name: String
    let lat: Double?
    let lon: Double?
    let admin: String?

    var id: String { name }
}

// MARK: - 9 个数据源固定顺序（国内在前）

enum SourceOrder {
    static let fixed: [String] = [
        "和风", "彩云", "GRAPES", "心知", "ECMWF", "GFS", "ICON", "GSM", "MET"
    ]

    /// 按固定顺序排列，缺失源排在末尾；保持传入顺序作为兜底。
    static func ordered(_ sources: [String]) -> [String] {
        var result: [String] = []
        for name in fixed where sources.contains(name) { result.append(name) }
        for name in sources where !fixed.contains(name) { result.append(name) }
        return result
    }
}
