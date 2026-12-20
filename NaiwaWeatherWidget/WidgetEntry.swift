//
//  WidgetEntry.swift
//  NaiwaWeatherWidget
//
//  TimelineEntry：Widget 时间线中的一个快照条目。
//  字段与契约第 3 节模型、第 4 节共享缓存一一对应；仅承载桌面/锁屏展示所需的最小快照。
//

import Foundation
import WidgetKit

/// 逐小时简要条目（中号桌面组件展示简要逐小时）。
struct HourlySnapshot: Identifiable, Equatable {
    let id: String
    let time: String
    let condition: String
    let temp: Double
}

/// Widget 展示用天气快照。
struct WeatherEntry: TimelineEntry {
    /// WidgetKit 要求的时间戳，用于时间线刷新调度。
    let date: Date

    // MARK: - 快照字段（契约第 3 节模型派生）

    /// 城市名（location.name）。
    let cityName: String
    /// 当前温度（current.temp），单位已按温度单位设置换算。
    let temperature: Double
    /// 体感温度（current.feelsLike）。
    let feelsLike: Double
    /// 天气状况（current.condition）。
    let condition: String
    /// 当日最高温（daily.first.tempHigh）。
    let highTemp: Double?
    /// 当日最低温（daily.first.tempLow）。
    let lowTemp: Double?
    /// 共识票数（current.votes）。
    let consensusVotes: Int
    /// 最近一次缓存写入时间（cache.weatherTimestamp，epoch 秒）。
    let updatedAt: Date?
    /// 是否夜间（依据日出日落或当前时刻派生；缺省为 false）。
    let isNight: Bool
    /// 温度单位展示字符串（℃ / ℉），来自 settings.tempUnit。
    let tempUnitString: String

    /// 简要逐小时（最多取前 6 条）。
    let hourly: [HourlySnapshot]

    /// 多源概况（各数据源 condition + temp，供大号组件展示）。
    let sourceSummary: [SourceSnapshot]

    /// 标识当前条目是否为占位（无缓存 / 缓存过期）。
    let isPlaceholder: Bool
}

/// 单个数据源概况快照。
struct SourceSnapshot: Identifiable, Equatable {
    let id: String
    let source: String
    let condition: String
    let temp: Double
}

extension WeatherEntry {
    /// 占位条目：无缓存或缓存过期时使用，展示友好空状态。
    static func placeholder(date: Date = Date(), tempUnitString: String = "℃") -> WeatherEntry {
        WeatherEntry(
            date: date,
            cityName: "等待定位",
            temperature: 0,
            feelsLike: 0,
            condition: "--",
            highTemp: nil,
            lowTemp: nil,
            consensusVotes: 0,
            updatedAt: nil,
            isNight: false,
            tempUnitString: tempUnitString,
            hourly: [],
            sourceSummary: [],
            isPlaceholder: true
        )
    }

    /// 温度格式化字符串，例如 `23°`。
    func formattedTemperature() -> String {
        String(format: "%.0f°", temperature)
    }

    /// 体感温度格式化字符串，例如 `体感 25°`。
    func formattedFeelsLike() -> String {
        String(format: "体感 %.0f°", feelsLike)
    }

    /// 高低温格式化字符串，例如 `高 26° / 低 18°`；缺字段时返回占位。
    func formattedHighLow() -> String {
        guard let high = highTemp, let low = lowTemp else { return "-- / --" }
        return String(format: "高 %.0f° / 低 %.0f°", high, low)
    }

    /// 更新时间格式化（HH:mm）；无时间时返回 `--:--`。
    func formattedUpdateTime() -> String {
        guard let updatedAt = updatedAt else { return "--:--" }
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: updatedAt)
    }
}
