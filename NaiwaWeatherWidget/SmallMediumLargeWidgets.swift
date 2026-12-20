//
//  SmallMediumLargeWidgets.swift
//  NaiwaWeatherWidget
//
//  桌面组件：systemSmall / systemMedium / systemLarge。
//  布局：
//  - 小：城市 + 温度 + 状况
//  - 中：温度 + 高低温 + 票数 + 简要逐小时
//  - 大：高低温 + 票数 + 多源概况 + 更新时间
//

import SwiftUI
import WidgetKit

// MARK: - 小尺寸桌面组件

struct SmallWeatherWidget: Widget {
    let kind = "NaiwaWeatherSmallWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherWidgetProvider()) { entry in
            SmallWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    WidgetBackground(isNight: entry.isNight)
                }
        }
        .configurationDisplayName("奶娃天气 · 小")
        .description("城市、当前温度与天气状况。")
        .supportedFamilies([.systemSmall])
    }
}

struct SmallWidgetView: View {
    let entry: WeatherEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(entry.cityName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                Spacer()
                Text(entry.tempUnitString)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text(entry.formattedTemperature())
                .font(.system(size: 36, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.7)

            Text(entry.condition)
                .font(.headline)
                .lineLimit(1)

            Spacer(minLength: 0)

            Text(entry.formattedFeelsLike())
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .widgetPlaceholder(entry: entry)
    }
}

// MARK: - 中尺寸桌面组件

struct MediumWeatherWidget: Widget {
    let kind = "NaiwaWeatherMediumWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherWidgetProvider()) { entry in
            MediumWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    WidgetBackground(isNight: entry.isNight)
                }
        }
        .configurationDisplayName("奶娃天气 · 中")
        .description("温度、高低温、共识票数与简要逐小时。")
        .supportedFamilies([.systemMedium])
    }
}

struct MediumWidgetView: View {
    let entry: WeatherEntry

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // 左侧：城市、温度、高低温、票数
            VStack(alignment: .leading, spacing: 6) {
                Text(entry.cityName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)

                Text(entry.formattedTemperature())
                    .font(.system(size: 30, weight: .bold, design: .rounded))

                Text(entry.formattedHighLow())
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 4) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption2)
                    Text("共识 \(entry.consensusVotes)/9")
                        .font(.caption)
                }
                .foregroundStyle(.secondary)
            }

            Divider()

            // 右侧：简要逐小时
            VStack(alignment: .leading, spacing: 8) {
                Text("逐小时")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if entry.hourly.isEmpty {
                    Text("暂无逐小时数据")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(entry.hourly.prefix(4)) { item in
                        HStack(spacing: 8) {
                            Text(item.time)
                                .font(.caption2)
                                .frame(width: 40, alignment: .leading)
                            Image(systemName: conditionIcon(item.condition, isNight: entry.isNight))
                                .font(.caption2)
                            Text(String(format: "%.0f°", item.temp))
                                .font(.caption2)
                        }
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .widgetPlaceholder(entry: entry)
    }
}

// MARK: - 大尺寸桌面组件

struct LargeWeatherWidget: Widget {
    let kind = "NaiwaWeatherLargeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherWidgetProvider()) { entry in
            LargeWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    WidgetBackground(isNight: entry.isNight)
                }
        }
        .configurationDisplayName("奶娃天气 · 大")
        .description("高低温、共识票数、多源概况与更新时间。")
        .supportedFamilies([.systemLarge])
    }
}

struct LargeWidgetView: View {
    let entry: WeatherEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // 头部：城市 + 温度 + 状况
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.cityName)
                        .font(.headline)
                    Text(entry.condition)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text(entry.formattedTemperature())
                        .font(.system(size: 30, weight: .bold, design: .rounded))
                    Text(entry.formattedHighLow())
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            // 票数行
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                Text("共识票数 \(entry.consensusVotes)/9")
                Spacer()
                Text("更新 \(entry.formattedUpdateTime())")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .font(.caption)

            Divider()

            // 多源概况
            Text("多源概况")
                .font(.caption)
                .foregroundStyle(.secondary)

            if entry.sourceSummary.isEmpty {
                Text("暂无数据源概况")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 2), spacing: 8) {
                    ForEach(entry.sourceSummary.prefix(6)) { source in
                        HStack(spacing: 6) {
                            Image(systemName: conditionIcon(source.condition, isNight: entry.isNight))
                                .font(.caption2)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(source.source)
                                    .font(.caption2)
                                    .lineLimit(1)
                                Text(String(format: "%.0f°", source.temp))
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .widgetPlaceholder(entry: entry)
    }
}

// MARK: - 共享视图辅助

/// 组件背景：随昼夜切换浅色 / 深色渐变。
struct WidgetBackground: View {
    let isNight: Bool

    var body: some View {
        LinearGradient(
            colors: isNight
                ? [Color(red: 0.08, green: 0.10, blue: 0.20), Color(red: 0.16, green: 0.18, blue: 0.32)]
                : [Color(red: 0.72, green: 0.85, blue: 0.98), Color(red: 0.90, green: 0.95, blue: 1.00)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

extension View {
    /// 占位条目覆盖层：无缓存时展示友好提示。
    @ViewBuilder
    func widgetPlaceholder(entry: WeatherEntry) -> some View {
        if entry.isPlaceholder {
            ZStack {
                self
                Text("下拉主 App 刷新天气")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        } else {
            self
        }
    }
}

/// 依据 condition 文本映射 SF Symbol；夜间晴况使用月亮图标。
func conditionIcon(_ condition: String, isNight: Bool) -> String {
    let text = condition.lowercased()
    if text.contains("雷") { return "cloud.bolt.rain.fill" }
    if text.contains("雪") { return "cloud.snow.fill" }
    if text.contains("雨") { return "cloud.rain.fill" }
    if text.contains("阴") { return "cloud.fill" }
    if text.contains("云") || text.contains("多云") { return "cloud.sun.fill" }
    if text.contains("晴") { return isNight ? "moon.stars.fill" : "sun.max.fill" }
    return "cloud.sun.fill"
}
