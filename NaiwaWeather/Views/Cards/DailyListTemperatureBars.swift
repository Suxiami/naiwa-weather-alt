//
//  DailyListTemperatureBars.swift
//  NaiwaWeather
//
//  7 天列表 + 温度区间条（按当日高低温在全周范围内归一）。
//

import SwiftUI

struct DailyListTemperatureBars: View {

    @EnvironmentObject private var appState: AppState

    let weather: WeatherData

    @State private var selected: VoteBreakdownData?

    private var days: [DailyItem] { Array(weather.daily.prefix(7)) }

    private var weekLow: Double { days.map(\.tempLow).min() ?? 0 }
    private var weekHigh: Double { days.map(\.tempHigh).max() ?? 1 }

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("温度区间", systemImage: "chart.bar.xaxis")
                    .font(.headline)
                    .foregroundStyle(.white)

                ForEach(days) { item in
                    Button {
                        selected = VoteBreakdownData(
                            title: Formatters.dayLabel(item.date, timezone: weather.timezone),
                            voteDetail: item.voteDetail,
                            sources: item.sources
                        )
                        Haptics.tap()
                    } label: {
                        DailyBarRow(item: item, weekLow: weekLow, weekHigh: weekHigh, timezone: weather.timezone)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .sheet(item: $selected) { data in
            VoteBreakdownSheet(data: data)
                .environmentObject(appState)
        }
    }

    private func position(_ temp: Double) -> CGFloat {
        guard weekHigh > weekLow else { return 0.5 }
        return CGFloat((temp - weekLow) / (weekHigh - weekLow))
    }
}

private struct DailyBarRow: View {

    @EnvironmentObject private var appState: AppState

    let item: DailyItem
    let weekLow: Double
    let weekHigh: Double
    let timezone: String

    private var category: WeatherCategory { .classify(item.condition, isNight: false) }

    var body: some View {
        HStack(spacing: 12) {
            Text(Formatters.dayLabel(item.date, timezone: timezone))
                .font(.subheadline)
                .foregroundStyle(.white)
                .frame(width: 52, alignment: .leading)

            Image(systemName: category.iconName)
                .font(.system(size: 18))
                .foregroundStyle(.white)

            Text(Formatters.temperature(celsius: item.tempLow, unit: appState.tempUnit))
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))

            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(.white.opacity(0.15))
                    Capsule()
                        .fill(LinearGradient(colors: [.cyan, .orange], startPoint: .leading, endPoint: .trailing))
                        .frame(width: barWidth(in: proxy.size.width))
                        .offset(x: barOffset(in: proxy.size.width))
                }
            }
            .frame(height: 8)

            Text(Formatters.temperature(celsius: item.tempHigh, unit: appState.tempUnit))
                .font(.caption)
                .foregroundStyle(.white)
        }
        .padding(.vertical, 6)
    }

    private func normalized(_ temp: Double) -> CGFloat {
        guard weekHigh > weekLow else { return 0.5 }
        return CGFloat((temp - weekLow) / (weekHigh - weekLow))
    }

    private func barOffset(in width: CGFloat) -> CGFloat {
        normalized(item.tempLow) * width
    }

    private func barWidth(in width: CGFloat) -> CGFloat {
        let span = max(normalized(item.tempHigh) - normalized(item.tempLow), 0.05)
        return span * width
    }
}
