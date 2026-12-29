import Foundation
import WidgetKit

struct WeatherWidgetProvider: TimelineProvider {

    private let refreshInterval: TimeInterval = 3600

    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry.placeholder(
            date: Date(),
            tempUnitString: SharedCacheReader.readTempUnit().displayString
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (WeatherEntry) -> Void) {
        completion(makeEntry(date: Date(), isPlaceholder: context.isPreview))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<WeatherEntry>) -> Void) {
        let currentDate = Date()
        let entry = makeEntry(date: currentDate, isPlaceholder: false)

        let nextDate = currentDate.addingTimeInterval(refreshInterval)
        let timeline = Timeline(entries: [entry], policy: .after(nextDate))
        completion(timeline)
    }

    private func makeEntry(date: Date, isPlaceholder: Bool) -> WeatherEntry {
        let unit = SharedCacheReader.readTempUnit()

        guard let snapshot = SharedCacheReader.readWeatherSnapshot() else {
            return WeatherEntry.placeholder(date: date, tempUnitString: unit.displayString)
        }

        let weather = snapshot.weather
        let current = weather.current
        let today = weather.daily?.first

        let currentTemp = unit.convert(current?.temp ?? 0)
        let feelsLike = unit.convert(current?.feelsLike ?? 0)
        let highTemp = (today?.tempHigh).map { unit.convert($0) }
        let lowTemp = (today?.tempLow).map { unit.convert($0) }

        let hourly: [HourlySnapshot] = (weather.hourly ?? []).prefix(6).enumerated().map { index, item in
            HourlySnapshot(
                id: "\(index)-\(item.time)",
                time: ShortTimeFormatter.shortHour(from: item.time),
                condition: item.condition,
                temp: unit.convert(item.temp)
            )
        }

        let sourceSummary: [SourceSnapshot] = (current?.sources ?? []).enumerated().map { index, source in
            SourceSnapshot(
                id: "\(index)-\(source.source)",
                source: source.source,
                condition: source.condition,
                temp: unit.convert(source.temp)
            )
        }

        return WeatherEntry(
            date: date,
            cityName: weather.location?.name ?? "未知城市",
            temperature: currentTemp,
            feelsLike: feelsLike,
            condition: current?.condition ?? "--",
            highTemp: highTemp,
            lowTemp: lowTemp,
            consensusVotes: current?.votes ?? 0,
            updatedAt: snapshot.timestamp,
            isNight: SharedCacheReader.isNight(weather: weather, at: date),
            tempUnitString: unit.displayString,
            hourly: hourly,
            sourceSummary: sourceSummary,
            isPlaceholder: false
        )
    }
}

enum ShortTimeFormatter {
    static func shortHour(from time: String) -> String {
        let components = time.split(separator: ":")
        if let hour = components.first {
            return "\(hour)时"
        }
        return time
    }
}
