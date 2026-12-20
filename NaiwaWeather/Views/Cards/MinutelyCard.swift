//
//  MinutelyCard.swift
//  NaiwaWeather
//
//  未来两小时分钟降水柱状图 + 摘要。
//

import SwiftUI
import Charts

struct MinutelyCard: View {

    let summary: MinutelySummary

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("分钟降水", systemImage: "cloud.drizzle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)

                if let bars = summary.bars, !bars.isEmpty {
                    Chart(bars) { bar in
                        BarMark(
                            x: .value("时刻", bar.label),
                            y: .value("降水量", bar.precip)
                        )
                        .foregroundStyle(.cyan.opacity(0.8))
                        .cornerRadius(4)
                    }
                    .frame(height: 120)
                    .chartXAxis { AxisMarks(position: .bottom) }
                    .chartYAxis { AxisMarks(position: .leading) }
                }

                if let text = summary.summary, !text.isEmpty {
                    Text(text)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.9))
                }
            }
        }
    }
}
