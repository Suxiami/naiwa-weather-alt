//
//  HourlyListView.swift
//  NaiwaWeather
//
//  逐小时报表：温度折线 / 散点切换；空气、紫外线、风力、阵风色块行可开关；
//  点击某小时弹出投票拆分。
//

import SwiftUI
import Charts

struct HourlyListView: View {

    @EnvironmentObject private var appState: AppState

    let weather: WeatherData

    @State private var mode: ChartMode = .line
    @State private var showAir: Bool = true
    @State private var showUV: Bool = true
    @State private var showWind: Bool = true
    @State private var showGust: Bool = true
    @State private var selected: VoteBreakdownData?

    private var hours: [HourlyItem] { weather.hourly }

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                header

                Chart {
                    ForEach(Array(hours.enumerated()), id: \.offset) { index, item in
                        switch mode {
                        case .line:
                            LineMark(
                                x: .value("时间", index),
                                y: .value("温度", item.temp)
                            )
                            .foregroundStyle(.white)
                            .interpolationMethod(.catmullRom)
                        case .scatter:
                            PointMark(
                                x: .value("时间", index),
                                y: .value("温度", item.temp)
                            )
                            .foregroundStyle(.white)
                            .symbolSize(16)
                        }
                    }
                }
                .frame(height: 140)
                .chartXAxis { AxisMarks(position: .bottom) }
                .chartYAxis { AxisMarks(position: .leading) }

                toggleRow

                ForEach(hours.prefix(12)) { item in
                    HourlyRow(
                        item: item,
                        timezone: weather.timezone,
                        showAir: showAir,
                        showUV: showUV,
                        showWind: showWind,
                        showGust: showGust
                    )
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selected = VoteBreakdownData(
                            title: Formatters.time(item.time, timezone: weather.timezone),
                            voteDetail: item.voteDetail,
                            sources: item.sources
                        )
                        Haptics.tap()
                    }
                }
            }
        }
        .sheet(item: $selected) { data in
            VoteBreakdownSheet(data: data)
                .environmentObject(appState)
        }
    }

    // MARK: - 头部与折线 / 散点切换

    private var header: some View {
        HStack {
            Label("逐小时", systemImage: "clock.fill")
                .font(.headline)
                .foregroundStyle(.white)
            Spacer()
            Picker("展示方式", selection: $mode) {
                Text("折线").tag(ChartMode.line)
                Text("散点").tag(ChartMode.scatter)
            }
            .pickerStyle(.segmented)
            .frame(width: 150)
        }
    }

    // MARK: - 指标行开关

    private var toggleRow: some View {
        HStack(spacing: 10) {
            ToggleChip(title: "空气", isOn: $showAir)
            ToggleChip(title: "紫外线", isOn: $showUV)
            ToggleChip(title: "风力", isOn: $showWind)
            ToggleChip(title: "阵风", isOn: $showGust)
        }
    }

    private enum ChartMode {
        case line, scatter
    }
}

// MARK: - 开关小胶囊

private struct ToggleChip: View {

    let title: String
    @Binding var isOn: Bool

    var body: some View {
        Button {
            isOn.toggle()
            Haptics.selection()
        } label: {
            Text(title)
                .font(.caption)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(isOn ? Color.cyan.opacity(0.35) : Color.white.opacity(0.1), in: Capsule())
                .foregroundStyle(.white)
        }
    }
}

// MARK: - 逐小时行

private struct HourlyRow: View {

    @EnvironmentObject private var appState: AppState

    let item: HourlyItem
    let timezone: String
    let showAir: Bool
    let showUV: Bool
    let showWind: Bool
    let showGust: Bool

    private var category: WeatherCategory { .classify(item.condition, isNight: false) }

    var body: some View {
        HStack(spacing: 12) {
            Text(Formatters.time(item.time, timezone: timezone))
                .font(.subheadline)
                .foregroundStyle(.white)
                .frame(width: 52)
            Image(systemName: category.iconName)
                .font(.system(size: 18))
                .foregroundStyle(.white)
            Text(Formatters.temperature(celsius: item.temp, unit: appState.tempUnit))
                .font(.subheadline)
                .foregroundStyle(.white)
            Spacer()
            if showAir, let air = item.airQuality {
                MetricChip(text: air, color: .green)
            }
            if showUV, let uv = item.uvIndex {
                MetricChip(text: "UV \(Int(uv.rounded()))", color: .orange)
            }
            if showWind, let wind = item.windKmh {
                MetricChip(text: Formatters.wind(kmh: wind, unit: appState.windUnit), color: .blue)
            }
            if showGust, let gust = item.gustKmh {
                MetricChip(text: "阵风 \(Formatters.wind(kmh: gust, unit: appState.windUnit))", color: .purple)
            }
        }
        .padding(.vertical, 6)
    }
}

private struct MetricChip: View {

    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption2)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.25), in: Capsule())
            .foregroundStyle(.white)
    }
}
