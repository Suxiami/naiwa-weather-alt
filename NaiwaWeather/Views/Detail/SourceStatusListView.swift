//
//  SourceStatusListView.swift
//  NaiwaWeather
//
//  数据源状态列表（在线 / 离线、更新时间、备注）。
//

import SwiftUI

struct SourceStatusListView: View {

    let status: [SourceStatus]

    var body: some View {
        WeatherCard {
            VStack(alignment: .leading, spacing: 12) {
                Label("数据源状态", systemImage: "antenna.radiowaves.left.and.right")
                    .font(.headline)
                    .foregroundStyle(.white)

                if status.isEmpty {
                    Text("暂无数据源信息")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                } else {
                    ForEach(status) { item in
                        SourceStatusRow(item: item)
                    }
                }
            }
        }
    }
}

private struct SourceStatusRow: View {

    let item: SourceStatus

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(item.online ? Color.green : Color.red)
                .frame(width: 10, height: 10)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.source)
                    .font(.subheadline)
                    .foregroundStyle(.white)
                if let note = item.note, !note.isEmpty {
                    Text(note)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.7))
                }
            }

            Spacer()

            if let updated = item.updatedAt {
                Text(Formatters.timestamp(updated, timezone: nil))
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(10)
        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
    }
}
