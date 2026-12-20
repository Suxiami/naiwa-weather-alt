//
//  MetricDetailView.swift
//  NaiwaWeather
//
//  单指标详情页，带逐小时曲线（Charts LineMark）。
//

import SwiftUI
import Charts

struct MetricDetailView: View {

    @EnvironmentObject private var appState: AppState

    let kind: MetricKind
    let weather: WeatherData

    private var hours: [HourlyItem] { weather.hourly }

    var body: some View {
        List {
            Section(kind.title) {
                if let series = numericSeries {
                    Chart {
                        ForEach(Array(series.enumerated()), id: \.offset) { index, value in
                            LineMark(
                                x: .value("时间", index),
                                y: .value(kind.title, value)
                            )
                            .foregroundStyle(.cyan)
                            .interpolationMethod(.catmullRom)
                            PointMark(
                                x: .value("时间", index),
                                y: .value(kind.title, value)
                            )
                            .symbolSize(8)
                        }
                    }
                    .frame(height: 200)
                    .chartXAxis { AxisMarks(position: .bottom) }
                    .chartYAxis { AxisMarks(position: .leading) }
                } else {
                    Text("该指标暂无连续曲线，可查看下方逐小时数据。")
                        .foregroundStyle(.secondary)
                }
            }

            Section("逐小时数据") {
                ForEach(hours) { item in
                    HStack {
                        Text(Formatters.time(item.time, timezone: weather.timezone))
                            .foregroundStyle(.secondary)
                        Spacer()
                        Text(rowValue(for: item))
                    }
                }
            }
        }
        .navigationTitle(kind.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 数值序列（空气为文本，不画曲线）

    private var numericSeries: [Double]? {
        switch kind {
        case .feelsLike:
            return hours.map { $0.feelsLike ?? $0.temp }
        case .wind:
            return hours.compactMap { $0.windKmh }
        case .humidity:
            return hours.compactMap { $0.humidity }
        case .airQuality:
            return nil
        }
    }

    private func rowValue(for item: HourlyItem) -> String {
        switch kind {
        case .feelsLike:
            return Formatters.temperature(celsius: item.feelsLike ?? item.temp, unit: appState.tempUnit)
        case .wind:
            return Formatters.wind(kmh: item.windKmh, unit: appState.windUnit)
        case .humidity:
            return Formatters.humidity(item.humidity)
        case .airQuality:
            return item.airQuality ?? "--"
        }
    }
}
