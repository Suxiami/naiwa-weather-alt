//
//  MetricGridCard.swift
//  NaiwaWeather
//
//  四宫格：体感 / 风力阵风 / 湿度 / 空气质量；点击进详情。
//

import SwiftUI

/// 指标类型，供 MetricDetailView 使用。
enum MetricKind: String, CaseIterable, Identifiable {
    case feelsLike
    case wind
    case humidity
    case airQuality

    var id: String { rawValue }

    var title: String {
        switch self {
        case .feelsLike: return "体感温度"
        case .wind: return "风力阵风"
        case .humidity: return "湿度"
        case .airQuality: return "空气质量"
        }
    }

    var iconName: String {
        switch self {
        case .feelsLike: return "thermometer.medium"
        case .wind: return "wind"
        case .humidity: return "humidity.fill"
        case .airQuality: return "aqi.medium"
        }
    }
}

struct MetricGridCard: View {

    @EnvironmentObject private var appState: AppState

    let weather: WeatherData

    private var current: CurrentWeather { weather.current }
    private var firstHour: HourlyItem? { weather.hourly.first }

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("详细指标", systemImage: "square.grid.2x2.fill")
                    .font(.headline)
                    .foregroundStyle(.white)

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(MetricKind.allCases) { kind in
                        NavigationLink {
                            MetricDetailView(kind: kind, weather: weather)
                        } label: {
                            MetricTile(kind: kind, weather: weather)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }
}

private struct MetricTile: View {

    @EnvironmentObject private var appState: AppState

    let kind: MetricKind
    let weather: WeatherData

    private var current: CurrentWeather { weather.current }
    private var firstHour: HourlyItem? { weather.hourly.first }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(kind.title, systemImage: kind.iconName)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.8))
            Text(value)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }

    private var value: String {
        switch kind {
        case .feelsLike:
            return Formatters.temperature(celsius: current.feelsLike, unit: appState.tempUnit)
        case .wind:
            return Formatters.wind(kmh: current.windKmh, unit: appState.windUnit)
        case .humidity:
            return Formatters.humidity(current.humidity)
        case .airQuality:
            return firstHour?.airQuality ?? "--"
        }
    }

    private var subtitle: String {
        switch kind {
        case .feelsLike:
            return "实际 \(Formatters.temperature(celsius: current.temp, unit: appState.tempUnit))"
        case .wind:
            if let gust = firstHour?.gustKmh {
                return "阵风 \(Formatters.wind(kmh: gust, unit: appState.windUnit))"
            }
            return "暂无阵风数据"
        case .humidity:
            return "相对湿度"
        case .airQuality:
            return "逐小时变化"
        }
    }
}
