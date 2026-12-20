//
//  LifeIndexGridView.swift
//  NaiwaWeather
//
//  生活指数网格（穿衣、洗车、运动、紫外线、感冒、晾晒等，由天气派生）。
//

import SwiftUI

struct LifeIndexGridView: View {

    @EnvironmentObject private var appState: AppState

    let weather: WeatherData

    private var current: CurrentWeather { weather.current }
    private var today: DailyItem? { weather.daily.first }

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("生活指数", systemImage: "heart.text.square.fill")
                    .font(.headline)
                    .foregroundStyle(.white)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(indices) { index in
                        LifeIndexTile(index: index)
                    }
                }
            }
        }
    }

    // MARK: - 指数派生

    private var indices: [LifeIndex] {
        var result: [LifeIndex] = []

        let temp = current.temp
        result.append(LifeIndex(
            name: "穿衣",
            level: temp >= 28 ? "短袖" : temp >= 20 ? "薄外套" : temp >= 10 ? "外套" : "厚棉衣",
            iconName: "shirt",
            color: .orange
        ))

        let rainProb = today?.rainProb ?? 0
        result.append(LifeIndex(
            name: "洗车",
            level: rainProb > 30 ? "不宜" : "适宜",
            iconName: "car.fill",
            color: rainProb > 30 ? .red : .green
        ))

        let wind = current.windKmh
        let rainy = current.condition.contains("雨")
        result.append(LifeIndex(
            name: "运动",
            level: rainy || wind > 30 ? "不宜" : "适宜",
            iconName: "figure.run",
            color: rainy || wind > 30 ? .red : .green
        ))

        let uv = today?.uvIndex ?? 0
        result.append(LifeIndex(
            name: "紫外线",
            level: uv >= 8 ? "很强" : uv >= 5 ? "较强" : uv >= 3 ? "中等" : "较弱",
            iconName: "sun.max.fill",
            color: .yellow
        ))

        let humidity = current.humidity
        result.append(LifeIndex(
            name: "感冒",
            level: humidity < 30 || humidity > 80 ? "易发" : "注意",
            iconName: "lungs.fill",
            color: .purple
        ))

        result.append(LifeIndex(
            name: "晾晒",
            level: rainProb > 30 ? "不宜" : "适宜",
            iconName: "lines.measurement.horizontal",
            color: rainProb > 30 ? .red : .green
        ))

        return result
    }
}

private struct LifeIndex: Identifiable {
    let id = UUID()
    let name: String
    let level: String
    let iconName: String
    let color: Color
}

private struct LifeIndexTile: View {

    let index: LifeIndex

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: index.iconName)
                .font(.system(size: 22))
                .foregroundStyle(index.color)
            Text(index.name)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
            Text(index.level)
                .font(.caption2)
                .foregroundStyle(.white)
        }
        .padding(10)
        .frame(maxWidth: .infinity)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }
}
