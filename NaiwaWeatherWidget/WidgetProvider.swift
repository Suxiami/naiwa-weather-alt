//
//  WidgetProvider.swift
//  NaiwaWeatherWidget
//
//  TimelineProvider：从 App Group 缓存组装 TimelineEntry；
//  无缓存、解码失败或缓存过期时返回占位条目。刷新策略：按小时刷新。
//

import Foundation
import WidgetKit

/// 天气 Widget 的时间线提供者。
struct WeatherWidgetProvider: TimelineProvider {

    /// 缓存有效期与刷新间隔（秒），与契约“按小时刷新”一致。
    private let refreshInterval: TimeInterval = 3600

    // MARK: TimelineProvider 必备三方法

    /// 占位条目：Widget 库预览、无缓存时展示。
    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry.placeholder(
            date: Date(),
            tempUnitString: SharedCacheReader.readTempUnit().displayString
        )
    }

    /// 快照：用于 Widget 快速预览；同步读取本地缓存，不发起网络请求。
    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
        completion(makeEntry(date: Date(), isPlaceholder: context.isPreview))
    }

    /// 时间线：当前条目 + 一小时后的下次刷新；缓存变化由主 App 通过 WidgetCenter 触发刷新。
    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        let currentDate = Date()
        let entry = makeEntry(date: currentDate, isPlaceholder: false)

        // 一小时后调度下一次刷新。
        let nextDate = currentDate.addingTimeInterval(refreshInterval)
        let timeline = Timeline(entries: [entry], policy: .after(nextDate))
        completion(timeline)
    }

    // MARK: - 条目组装

    /// 从共享缓存组装条目；缓存不可用时返回占位条目。
    private func makeEntry(date: Date, isPlaceholder: Bool) -> WeatherEntry {
        let unit = SharedCacheReader.readTempUnit()

        guard let snapshot = SharedCacheReader.readWeatherSnapshot() else {
            return WeatherEntry.placeholder(date: date, tempUnitString: unit.displayString)
        }

        let weather = snapshot.weather
        let current = weather.current
        let today = weather.daily?.first

        // 温度换算到当前单位。
        let currentTemp = unit.convert(current?.temp ?? 0)
        let feelsLike = unit.convert(current?.feelsLike ?? 0)
        let highTemp = (today?.tempHigh).map { unit.convert($0) }
        let lowTemp = (today?.tempLow).map { unit.convert($0) }

        // 简要逐小时：取前 6 条，温度换算到当前单位。
        let hourly: [HourlySnapshot] = (weather.hourly ?? []).prefix(6).enumerated().map { index, item in
            HourlySnapshot(
                id: "\(index)-\(item.time)",
                time: ShortTimeFormatter.shortHour(from: item.time),
                condition: item.condition,
                temp: unit.convert(item.temp)
            )
        }

        // 多源概况：优先 current.sources，其次 voteDetail。
        let sourceSummary: [SourceSnapshot] = (current?.sources ?? []).enumerated().map { index, source in
            SourceSnapshot(
                id: "\(index)-\(source.source)",
                source: source.source,
                condition: source.condition,
                temp: unit.convert(source.temp)
            )
        }

        return WeatherEntry(
            date: date,
            cityName: weather.location?.name ?? "未知城市",
            temperature: currentTemp,
            feelsLike: feelsLike,
            condition: current?.condition ?? "--",
            highTemp: highTemp,
            lowTemp: lowTemp,
            consensusVotes: current?.votes ?? 0,
            updatedAt: snapshot.timestamp,
            isNight: SharedCacheReader.isNight(weather: weather, at: date),
            tempUnitString: unit.displayString,
            hourly: hourly,
            sourceSummary: sourceSummary,
            isPlaceholder: false
        )
    }
}

/// 小时时间短格式化（HH:mm → HH）。
enum ShortTimeFormatter {
    static func shortHour(from time: String) -> String {
        let components = time.split(separator: ":")
        if let hour = components.first {
            return "\(hour)时"
        }
        return time
    }
}
