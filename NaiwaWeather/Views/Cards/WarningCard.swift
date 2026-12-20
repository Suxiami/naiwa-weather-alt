//
//  WarningCard.swift
//  NaiwaWeather
//
//  预警卡列表。
//

import SwiftUI

struct WarningCard: View {

    let warnings: [Warning]

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("天气预警", systemImage: "exclamationmark.triangle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)

                ForEach(warnings) { warning in
                    WarningRow(warning: warning)
                }
            }
        }
    }
}

private struct WarningRow: View {

    let warning: Warning

    private var levelColor: Color {
        switch warning.level {
        case "红", "红色": return .red
        case "橙", "橙色": return .orange
        case "黄", "黄色": return .yellow
        default: return .blue
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(warning.level)
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(levelColor, in: Capsule())
                Text(warning.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                Spacer()
            }
            Text(warning.description)
                .font(.footnote)
                .foregroundStyle(.white.opacity(0.85))
            if let start = warning.start, let end = warning.end {
                Text("\(Formatters.timestamp(start, timezone: nil)) – \(Formatters.timestamp(end, timezone: nil))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(12)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
    }
}
