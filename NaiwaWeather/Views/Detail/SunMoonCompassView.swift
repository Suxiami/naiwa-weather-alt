//
//  SunMoonCompassView.swift
//  NaiwaWeather
//
//  日出日落弧线 + 月相；风向罗盘。
//

import SwiftUI

struct SunMoonCompassView: View {

    @EnvironmentObject private var appState: AppState

    let weather: WeatherData

    private var today: DailyItem? { weather.daily.first }
    private var current: CurrentWeather { weather.current }

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("日出日落 · 月相", systemImage: "sun.haze.fill")
                    .font(.headline)
                    .foregroundStyle(.white)

                HStack(spacing: 16) {
                    SunArcView(sunrise: today?.sunrise, sunset: today?.sunset, timezone: weather.timezone)
                    MoonPhaseView(phase: today?.moonPhase)
                }

                WindCompassView(windKmh: current.windKmh, windUnit: appState.windUnit)
            }
        }
    }
}

// MARK: - 日出日落弧线

private struct SunArcView: View {

    let sunrise: String?
    let sunset: String?
    let timezone: String

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Path { path in
                    path.move(to: CGPoint(x: 20, y: 70))
                    path.addQuadCurve(to: CGPoint(x: 140, y: 70), control: CGPoint(x: 80, y: 0))
                }
                .stroke(.white.opacity(0.5), style: StrokeStyle(lineWidth: 2, dash: [4, 4]))

                Circle()
                    .fill(.yellow)
                    .frame(width: 14, height: 14)
                    .position(x: 80, y: 34)
            }
            .frame(width: 160, height: 80)

            HStack {
                VStack(alignment: .leading) {
                    Text("日出")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                    Text(Formatters.time(sunrise, timezone: timezone))
                        .font(.subheadline)
                        .foregroundStyle(.white)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("日落")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                    Text(Formatters.time(sunset, timezone: timezone))
                        .font(.subheadline)
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

// MARK: - 月相

private struct MoonPhaseView: View {

    let phase: String?

    private var moonIcon: String {
        guard let phase else { return "moon" }
        switch phase {
        case let p where p.contains("满"): return "moon.fill"
        case let p where p.contains("新"): return "moon"
        case let p where p.contains("上弦"): return "moon.lefthalf.fill"
        case let p where p.contains("下弦"): return "moon.righthalf.fill"
        default: return "moon.stars.fill"
        }
    }

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: moonIcon)
                .font(.system(size: 30))
                .foregroundStyle(.white)
            Text(phase ?? "暂无月相")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.85))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 风向罗盘

private struct WindCompassView: View {

    let windKmh: Double
    let windUnit: WindUnit

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(.white.opacity(0.2), lineWidth: 2)
                    .frame(width: 90, height: 90)
                Text("N")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
                    .offset(y: -34)
                Image(systemName: "location.north.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(.cyan)
                    .rotationEffect(.degrees(45))
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("风力")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                Text(Formatters.wind(kmh: windKmh, unit: windUnit))
                    .font(.subheadline)
                    .foregroundStyle(.white)
                Text("风向数据待接口提供")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
        }
    }
}
