//
//  DailyHorizontalCards.swift
//  NaiwaWeather
//
//  7 天横滑卡，升降温标签（↑ / ↓ / 持平）。
//

import SwiftUI

struct DailyHorizontalCards: View {

    @EnvironmentObject private var appState: AppState

    let weather: WeatherData

    private var days: [DailyItem] { Array(weather.daily.prefix(7)) }

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("未来七天", systemImage: "calendar")
                    .font(.headline)
                    .foregroundStyle(.white)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(days.enumerated()), id: \.offset) { index, item in
                            HorizontalDayCard(
                                item: item,
                                previous: index > 0 ? days[index - 1] : nil,
                                timezone: weather.timezone
                            )
                        }
                    }
                }
            }
        }
    }
}

private struct HorizontalDayCard: View {

    @EnvironmentObject private var appState: AppState

    let item: DailyItem
    let previous: DailyItem?
    let timezone: String

    private var category: WeatherCategory { .classify(item.condition, isNight: false) }

    private var trend: Trend {
        guard let previous else { return .flat }
        let diff = item.tempHigh - previous.tempHigh
        if diff > 0.5 { return .up(diff) }
        if diff < -0.5 { return .down(-diff) }
        return .flat
    }

    var body: some View {
        VStack(spacing: 10) {
            Text(Formatters.dayLabel(item.date, timezone: timezone))
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
            Image(systemName: category.iconName)
                .font(.system(size: 26))
                .foregroundStyle(.white)
            HStack(spacing: 6) {
                Text(Formatters.temperature(celsius: item.tempHigh, unit: appState.tempUnit))
                Text(Formatters.temperature(celsius: item.tempLow, unit: appState.tempUnit))
                    .foregroundStyle(.white.opacity(0.7))
            }
            .font(.subheadline)
            .foregroundStyle(.white)
            trendLabel
        }
        .padding(14)
        .frame(width: 92)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder
    private var trendLabel: some View {
        switch trend {
        case .up(let diff):
            Label("↑ \(Int(diff.rounded()))", systemImage: "arrow.up")
                .font(.caption)
                .foregroundStyle(.orange)
        case .down(let diff):
            Label("↓ \(Int(diff.rounded()))", systemImage: "arrow.down")
                .font(.caption)
                .foregroundStyle(.cyan)
        case .flat:
            Text("持平")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    private enum Trend {
        case up(Double)
        case down(Double)
        case flat
    }
}
