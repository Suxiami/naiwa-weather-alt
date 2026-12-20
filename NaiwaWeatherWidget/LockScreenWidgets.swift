//
//  LockScreenWidgets.swift
//  NaiwaWeatherWidget
//
//  锁屏组件：accessoryCircular（圆形）、accessoryRectangular（矩形）、accessoryInline（单行文字）。
//  遵循 WidgetKit 锁屏着色规范：使用单色 / 模板视图，不依赖彩色背景。
//

import SwiftUI
import WidgetKit

// MARK: - 圆形锁屏组件

struct CircularLockScreenWidget: Widget {
    let kind = "NaiwaWeatherCircularLockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherWidgetProvider()) { entry in
            CircularLockScreenView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
        }
        .configurationDisplayName("奶娃天气 · 圆形")
        .description("锁屏圆形：温度与状况图标。")
        .supportedFamilies([.accessoryCircular])
    }
}

struct CircularLockScreenView: View {
    let entry: WeatherEntry

    var body: some View {
        VStack(spacing: 2) {
            Image(systemName: conditionIcon(entry.condition, isNight: entry.isNight))
                .font(.system(size: 14))
            Text(String(format: "%.0f°", entry.temperature))
                .font(.system(size: 14, weight: .semibold, design: .rounded))
        }
        .widgetAccentable()
    }
}

// MARK: - 矩形锁屏组件

struct RectangularLockScreenWidget: Widget {
    let kind = "NaiwaWeatherRectangularLockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherWidgetProvider()) { entry in
            RectangularLockScreenView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
        }
        .configurationDisplayName("奶娃天气 · 矩形")
        .description("锁屏矩形：城市、温度、高低温与票数。")
        .supportedFamilies([.accessoryRectangular])
    }
}

struct RectangularLockScreenView: View {
    let entry: WeatherEntry

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: conditionIcon(entry.condition, isNight: entry.isNight))
                .font(.system(size: 20))

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.cityName)
                    .font(.subheadline)
                    .lineLimit(1)
                Text(entry.formattedHighLow())
                    .font(.caption)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text(String(format: "%.0f°", entry.temperature))
                    .font(.headline)
                Text("共识 \(entry.consensusVotes)/9")
                    .font(.caption2)
            }
        }
        .widgetAccentable()
    }
}

// MARK: - 单行锁屏组件

struct InlineLockScreenWidget: Widget {
    let kind = "NaiwaWeatherInlineLockWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: WeatherWidgetProvider()) { entry in
            InlineLockScreenView(entry: entry)
                .containerBackground(for: .widget) { Color.clear }
        }
        .configurationDisplayName("奶娃天气 · 单行")
        .description("锁屏单行：城市、温度、状况。")
        .supportedFamilies([.accessoryInline])
    }
}

struct InlineLockScreenView: View {
    let entry: WeatherEntry

    var body: some View {
        Label {
            Text("\(entry.cityName) \(String(format: "%.0f°", entry.temperature)) \(entry.condition)")
        } icon: {
            Image(systemName: conditionIcon(entry.condition, isNight: entry.isNight))
        }
        .widgetAccentable()
    }
}
