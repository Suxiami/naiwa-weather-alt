import SwiftUI

struct CurrentWeatherHeader: View {

    @EnvironmentObject private var appState: AppState

    let weather: WeatherData

    private var current: CurrentWeather { weather.current }
    private var unit: TempUnit { appState.tempUnit }
    private var isNight: Bool { WeatherBackgroundView.isNight(weather: weather) }
    private var category: WeatherCategory { .classify(current.condition, isNight: isNight) }

    private var today: DailyItem? { weather.daily.first }

    var body: some View {
        VStack(spacing: 12) {
            topRow
            mainTemperature
            highLowRow
        }
        .padding(.vertical, 8)
    }

    private var topRow: some View {
        HStack {
            Button {
                appState.requestLocation()
                Haptics.tap()
            } label: {
                Image(systemName: "location.fill")
                    .foregroundStyle(.white)
                    .padding(8)
                    .background(.white.opacity(0.15), in: Circle())
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(weather.location.name)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.white)
                if let admin = weather.location.admin, !admin.isEmpty {
                    Text(admin)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.75))
                }
            }

            Spacer()

            voteBadge
        }
    }

    private var voteBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "person.2.fill")
                .font(.caption)
            Text("\(current.votes)/9")
                .font(.subheadline.weight(.medium))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(.white.opacity(0.15), in: Capsule())
    }

    private var mainTemperature: some View {
        HStack(alignment: .center, spacing: 16) {
            Image(systemName: category.iconName)
                .font(.system(size: 46))
                .foregroundStyle(.white)

            VStack(alignment: .leading, spacing: 4) {
                Text(Formatters.temperature(celsius: current.temp, unit: unit))
                    .font(.system(size: 56, weight: .thin, design: .default))
                    .foregroundStyle(.white)
                Text("体感 \(Formatters.temperature(celsius: current.feelsLike, unit: unit))")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }

            Spacer()

            Text(current.condition)
                .font(.headline)
                .foregroundStyle(.white)
        }
    }

    private var highLowRow: some View {
        HStack(spacing: 18) {
            Label {
                Text("最高 \(Formatters.temperature(celsius: today?.tempHigh, unit: unit))")
            } icon: {
                Image(systemName: "arrow.up")
            }
            Label {
                Text("最低 \(Formatters.temperature(celsius: today?.tempLow, unit: unit))")
            } icon: {
                Image(systemName: "arrow.down")
            }
            Spacer()
        }
        .font(.subheadline)
        .foregroundStyle(.white.opacity(0.9))
    }
}
