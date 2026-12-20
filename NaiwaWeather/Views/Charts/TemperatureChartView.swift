//
//  TemperatureChartView.swift
//  NaiwaWeather
//
//  逐小时温度折线 + 各源范围带（min–max band）+ 降雨概率柱；
//  可拖动 scrub 显示选中时刻。
//

import SwiftUI
import Charts

struct TemperatureChartView: View {

    @EnvironmentObject private var appState: AppState

    let weather: WeatherData

    @State private var selectedIndex: Int?

    private var hours: [HourlyItem] { weather.hourly }

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("温度趋势", systemImage: "chart.line.uptrend.xyaxis")
                    .font(.headline)
                    .foregroundStyle(.white)

                selectedSummary

                GeometryReader { proxy in
                    Chart {
                        ForEach(Array(hours.enumerated()), id: \.offset) { index, item in
                            if let band = range(for: item) {
                                AreaMark(
                                    x: .value("时间", index),
                                    yStart: .value("各源最低", band.min),
                                    yEnd: .value("各源最高", band.max)
                                )
                                .foregroundStyle(.white.opacity(0.14))
                            }

                            LineMark(
                                x: .value("时间", index),
                                y: .value("温度", item.temp)
                            )
                            .foregroundStyle(.white)
                            .interpolationMethod(.catmullRom)

                            PointMark(
                                x: .value("时间", index),
                                y: .value("温度", item.temp)
                            )
                            .foregroundStyle(.white)
                            .symbolSize(index == selectedIndex ? 18 : 6)

                            if let prob = item.rainProb {
                                BarMark(
                                    x: .value("时间", index),
                                    y: .value("降雨概率", prob)
                                )
                                .foregroundStyle(.cyan.opacity(0.35))
                                .cornerRadius(3)
                            }
                        }
                    }
                    .frame(height: 180)
                    .chartXAxis {
                        AxisMarks(position: .bottom) { value in
                            AxisValueLabel {
                                if let index = value.as(Int.self), index < hours.count {
                                    Text(Formatters.time(hours[index].time, timezone: weather.timezone))
                                        .font(.caption2)
                                }
                            }
                        }
                    }
                    .chartYAxis { AxisMarks(position: .leading) }
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { value in
                                guard !hours.isEmpty else { return }
                                let ratio = value.location.x / proxy.size.width
                                let index = Int(round(ratio * CGFloat(hours.count - 1)))
                                selectedIndex = min(max(index, 0), hours.count - 1)
                                Haptics.selection()
                            }
                    )
                }
                .frame(height: 180)
            }
        }
    }

    // MARK: - 选中时刻摘要

    @ViewBuilder
    private var selectedSummary: some View {
        if let index = selectedIndex, index < hours.count {
            let item = hours[index]
            HStack(spacing: 12) {
                Text(Formatters.time(item.time, timezone: weather.timezone))
                    .font(.subheadline)
                    .foregroundStyle(.white)
                Text(Formatters.temperature(celsius: item.temp, unit: appState.tempUnit))
                    .font(.subheadline)
                    .foregroundStyle(.white)
                Text(item.condition)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                if let prob = item.rainProb {
                    Text("降水 \(Formatters.probability(prob))")
                        .font(.caption)
                        .foregroundStyle(.cyan)
                }
            }
        } else {
            Text("拖动图表可查看逐小时详情")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
        }
    }

    // MARK: - 各源温度范围

    private func range(for item: HourlyItem) -> (min: Double, max: Double)? {
        let temps = (item.sources ?? []).map(\.temp) + (item.voteDetail ?? []).map(\.temp)
        guard temps.count >= 2, let min = temps.min(), let max = temps.max() else { return nil }
        return (min, max)
    }
}
