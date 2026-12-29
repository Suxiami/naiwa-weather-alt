import Foundation

enum Formatters {

    static func timeZone(_ identifier: String?) -> TimeZone {
        guard let identifier, let tz = TimeZone(identifier: identifier) else {
            return .current
        }
        return tz
    }

    private static let isoFormatter: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()

    private static let hourMinuteFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "HH:mm"
        return f
    }()

    static func parseDate(_ text: String?) -> Date? {
        guard let text, !text.isEmpty else { return nil }
        if let date = isoFormatter.date(from: text) { return date }
        if let date = hourMinuteFormatter.date(from: text) { return date }

        let fallback = ISO8601DateFormatter()
        return fallback.date(from: text)
    }

    private static func cachedFormatter(_ format: String, tz: TimeZone) -> DateFormatter {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = format
        f.timeZone = tz
        return f
    }

    static func time(_ text: String?, timezone: String?) -> String {
        guard let date = parseDate(text) else { return text ?? "--:--" }
        return cachedFormatter("HH:mm", tz: timeZone(timezone)).string(from: date)
    }

    static func dayLabel(_ dateText: String?, timezone: String?) -> String {
        guard let date = parseDate(dateText) else { return dateText ?? "--" }
        let tz = timeZone(timezone)
        let calendar = Calendar.current
        let dayDate = calendar.startOfDay(for: date)
        let today = calendar.startOfDay(for: Date())
        let diff = calendar.dateComponents([.day], from: today, to: dayDate).day ?? 0
        switch diff {
        case 0: return "今天"
        case 1: return "明天"
        default:
            let f = cachedFormatter("EEEE", tz: tz)
            return f.string(from: date)
        }
    }

    static func shortDate(_ dateText: String?, timezone: String?) -> String {
        guard let date = parseDate(dateText) else { return dateText ?? "--" }
        return cachedFormatter("MM-dd", tz: timeZone(timezone)).string(from: date)
    }

    static func timestamp(_ text: String?, timezone: String?) -> String {
        guard let date = parseDate(text) else { return text ?? "--" }
        return cachedFormatter("MM-dd HH:mm", tz: timeZone(timezone)).string(from: date)
    }

    static func humidity(_ value: Double?) -> String {
        guard let value else { return "--" }
        return "\(Int(value.rounded()))%"
    }

    static func probability(_ value: Double?) -> String {
        guard let value else { return "--" }
        let p = value > 1 ? value : value * 100
        return "\(Int(p.rounded()))%"
    }

    static func wind(kmh: Double?, unit: WindUnit) -> String {
        guard let kmh else { return "--" }
        let converted = unit.convert(kmh: kmh)
        return String(format: "%.1f %@", converted, unit.symbol)
    }

    static func temperature(celsius: Double?, unit: TempUnit) -> String {
        guard let celsius else { return "--" }
        let converted = unit.convert(celsius: celsius)
        return String(format: "%.0f°", converted)
    }
}
