//
//  DayCardPair.swift
//  NaiwaWeather
//
//  今天 / 明天双卡。
//

import SwiftUI

struct DayCardPair: View {

    @EnvironmentObject private var appState: AppState

    let weather: WeatherData

    private var days: [DailyItem] { Array(weather.daily.prefix(2)) }

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("今明天气", systemImage: "calendar.day.timeline.left")
                    .font(.headline)
                    .foregroundStyle(.white)

                HStack(spacing: 12) {
                    ForEach(days) { item in
                        DayCard(item: item, timezone: weather.timezone)
                    }
                }
            }
        }
    }
}

private struct DayCard: View {

    @EnvironmentObject private var appState: AppState

    let item: DailyItem
    let timezone: String

    private var isNight: Bool { false }
    private var category: WeatherCategory { .classify(item.condition, isNight: isNight) }

    var body: some View {
        VStack(spacing: 10) {
            Text(Formatters.dayLabel(item.date, timezone: timezone))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
            Image(systemName: category.iconName)
                .font(.system(size: 30))
                .foregroundStyle(.white)
            HStack(spacing: 8) {
                Text(Formatters.temperature(celsius: item.tempHigh, unit: appState.tempUnit))
                    .foregroundStyle(.white)
                Text(Formatters.temperature(celsius: item.tempLow, unit: appState.tempUnit))
                    .foregroundStyle(.white.opacity(0.7))
            }
            if let prob = item.rainProb {
                Text(Formatters.probability(prob))
                    .font(.caption)
                    .foregroundStyle(.cyan)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }
}
