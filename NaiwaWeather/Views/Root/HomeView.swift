import SwiftUI

struct HomeView: View {

    @EnvironmentObject private var appState: AppState

    @State private var appeared: Bool = false

    private var weather: WeatherData? { appState.weather }

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 16) {
                    content
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 32)
            }
            .background(WeatherBackgroundView(weather: weather))
            .navigationTitle("奶娃天气")
            .navigationBarTitleDisplayMode(.large)
            .refreshable {
                await appState.refresh()
            }
            .onAppear {
                guard appState.animationsEnabled else { appeared = true; return }
                withAnimation { appeared = true }
            }
        }
        .tint(.accentColor)
    }

    @ViewBuilder
    private var content: some View {
        if let weather {
            let cards: [AnyView] = makeCards(weather: weather)
            ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                card.entrance(index: index, enabled: appState.animationsEnabled, appear: appeared)
            }
        } else {
            placeholder
        }
    }

    private func makeCards(weather: WeatherData) -> [AnyView] {
        var cards: [AnyView] = []
        cards.append(AnyView(CurrentWeatherHeader(weather: weather)))

        if !weather.warnings.isEmpty {
            cards.append(AnyView(WarningCard(warnings: weather.warnings)))
        }
        if let summary = weather.minutelySummary {
            cards.append(AnyView(MinutelyCard(summary: summary)))
        }

        cards.append(AnyView(MetricGridCard(weather: weather)))
        cards.append(AnyView(TemperatureChartView(weather: weather)))
        cards.append(AnyView(HourlyListView(weather: weather)))
        cards.append(AnyView(DayCardPair(weather: weather)))
        cards.append(AnyView(CoolingAlertCard(weather: weather)))
        cards.append(AnyView(DailyHorizontalCards(weather: weather)))
        cards.append(AnyView(DailyListTemperatureBars(weather: weather)))
        cards.append(AnyView(SunMoonCompassView(weather: weather)))
        cards.append(AnyView(LifeIndexGridView(weather: weather)))
        cards.append(AnyView(SourceStatusListView(status: weather.sourceStatus)))
        return cards
    }

    @ViewBuilder
    private var placeholder: some View {
        VStack(spacing: 16) {
            if appState.isLoading {
                ProgressView()
                    .controlSize(.large)
                Text("正在获取天气…")
                    .foregroundStyle(.secondary)
            } else if let message = appState.errorMessage {
                Image(systemName: "exclamationmark.triangle")
                    .font(.largeTitle)
                    .foregroundStyle(.orange)
                Text(message)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                Button {
                    Task { await appState.refresh() }
                } label: {
                    Label("重新刷新", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.borderedProminent)
            } else {
                Image(systemName: "cloud.sun")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                Text("暂无天气数据，下拉即可刷新。")
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 320)
    }
}

private extension View {

    func entrance(index: Int, enabled: Bool, appear: Bool) -> some View {
        modifier(EntranceModifier(index: index, enabled: enabled, appear: appear))
    }
}

private struct EntranceModifier: ViewModifier {

    let index: Int
    let enabled: Bool
    let appear: Bool

    func body(content: Content) -> some View {
        if enabled {
            content
                .opacity(appear ? 1 : 0)
                .offset(y: appear ? 0 : 16)
                .animation(.easeOut(duration: 0.35).delay(Double(index) * 0.06), value: appear)
        } else {
            content
        }
    }
}
