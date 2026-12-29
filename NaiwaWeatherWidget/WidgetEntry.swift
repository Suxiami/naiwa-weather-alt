import Foundation
import WidgetKit

struct HourlySnapshot: Identifiable, Equatable {
    let id: String
    let time: String
    let condition: String
    let temp: Double
}

struct WeatherEntry: TimelineEntry {

    let date: Date

    let cityName: String

    let temperature: Double

    let feelsLike: Double

    let condition: String

    let highTemp: Double?

    let lowTemp: Double?

    let consensusVotes: Int

    let updatedAt: Date?

    let isNight: Bool

    let tempUnitString: String

    let hourly: [HourlySnapshot]

    let sourceSummary: [SourceSnapshot]

    let isPlaceholder: Bool
}

struct SourceSnapshot: Identifiable, Equatable {
    let id: String
    let source: String
    let condition: String
    let temp: Double
}

extension WeatherEntry {

    static func placeholder(date: Date = Date(), tempUnitString: String = "℃") -> WeatherEntry {
        WeatherEntry(
            date: date,
            cityName: "等待定位",
            temperature: 0,
            feelsLike: 0,
            condition: "--",
            highTemp: nil,
            lowTemp: nil,
            consensusVotes: 0,
            updatedAt: nil,
            isNight: false,
            tempUnitString: tempUnitString,
            hourly: [],
            sourceSummary: [],
            isPlaceholder: true
        )
    }

    func formattedTemperature() -> String {
        String(format: "%.0f°", temperature)
    }

    func formattedFeelsLike() -> String {
        String(format: "体感 %.0f°", feelsLike)
    }

    func formattedHighLow() -> String {
        guard let high = highTemp, let low = lowTemp else { return "-- / --" }
        return String(format: "高 %.0f° / 低 %.0f°", high, low)
    }

    func formattedUpdateTime() -> String {
        guard let updatedAt = updatedAt else { return "--:--" }
        let formatter = DateFormatter()
        formatter.locale = Locale.current
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: updatedAt)
    }
}
