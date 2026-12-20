//
//  VoteBreakdownSheet.swift
//  NaiwaWeather
//
//  投票拆分条形图（9 源固定顺序）+ 各源 condition / temp / rainProb 明细。
//

import SwiftUI
import Charts

/// 投票拆分展示数据，供逐小时条目、逐日条目复用。
struct VoteBreakdownData: Identifiable {
    let id = UUID()
    let title: String
    let voteDetail: [SourceVote]?
    let sources: [SourceCondition]?
}

struct VoteBreakdownSheet: View {

    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss

    let data: VoteBreakdownData

    private var rows: [SourceRow] {
        var voteMap: [String: SourceVote] = [:]
        for vote in data.voteDetail ?? [] { voteMap[vote.source] = vote }
        var sourceMap: [String: SourceCondition] = [:]
        for source in data.sources ?? [] { sourceMap[source.source] = source }
        let names = SourceOrder.ordered(Array(Set(voteMap.keys).union(sourceMap.keys)))

        return names.map { name in
            let vote = voteMap[name]
            let source = sourceMap[name]
            return SourceRow(
                source: name,
                condition: vote?.condition ?? source?.condition ?? "--",
                temp: vote?.temp ?? source?.temp ?? 0,
                rainProb: source?.rainProb,
                agrees: vote?.agrees
            )
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Chart(rows) { row in
                        BarMark(
                            x: .value("温度", row.temp),
                            y: .value("数据源", row.source)
                        )
                        .foregroundStyle(row.agrees == false ? Color.orange : Color.cyan)
                        .cornerRadius(4)
                    }
                    .frame(height: 220)
                    .chartXAxis { AxisMarks(position: .bottom) }
                }

                Section("各源明细") {
                    ForEach(rows) { row in
                        SourceRowView(row: row)
                    }
                }
            }
            .navigationTitle(data.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") { dismiss() }
                }
            }
        }
    }
}

// MARK: - 行模型

private struct SourceRow: Identifiable {
    let source: String
    let condition: String
    let temp: Double
    let rainProb: Double?
    let agrees: Bool?

    var id: String { source }
}

private struct SourceRowView: View {

    @EnvironmentObject private var appState: AppState

    let row: SourceRow

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.source)
                    .font(.subheadline.weight(.medium))
                Text(row.condition)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if let prob = row.rainProb {
                Text(Formatters.probability(prob))
                    .font(.caption)
                    .foregroundStyle(.cyan)
            }
            Text(Formatters.temperature(celsius: row.temp, unit: appState.tempUnit))
                .font(.subheadline)
            if let agrees = row.agrees {
                Image(systemName: agrees ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(agrees ? .green : .orange)
            }
        }
    }
}
