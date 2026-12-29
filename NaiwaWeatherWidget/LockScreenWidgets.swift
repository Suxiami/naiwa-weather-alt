import SwiftUI
import WidgetKit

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
