import Foundation

enum AppGroupStore {

    static let groupIdentifier = "group.com.suxiami.naiwaweather"

    private static let defaults: UserDefaults? = UserDefaults(suiteName: groupIdentifier)

    enum Key {
        static let baseURL = "api.baseURL"
        static let token = "api.token"
        static let tempUnit = "settings.tempUnit"
        static let windUnit = "settings.windUnit"
        static let refreshInterval = "settings.refreshInterval"
        static let animationsEnabled = "settings.animationsEnabled"
        static let savedCities = "cities.saved"
        static let selectedCity = "city.selected"
        static let weatherJSON = "cache.weatherJSON"
        static let weatherTimestamp = "cache.weatherTimestamp"
    }

    static func string(_ key: String) -> String {
        defaults?.string(forKey: key) ?? ""
    }

    static func setString(_ value: String, for key: String) {
        defaults?.set(value, forKey: key)
    }

    static func double(_ key: String, defaultValue: Double) -> Double {
        defaults?.double(forKey: key) ?? defaultValue
    }

    static func setDouble(_ value: Double, for key: String) {
        defaults?.set(value, forKey: key)
    }

    static func bool(_ key: String, defaultValue: Bool) -> Bool {
        defaults?.bool(forKey: key) ?? defaultValue
    }

    static func setBool(_ value: Bool, for key: String) {
        defaults?.set(value, forKey: key)
    }

    static func data(_ key: String) -> Data? {
        defaults?.data(forKey: key)
    }

    static func setData(_ value: Data?, for key: String) {
        if let value {
            defaults?.set(value, forKey: key)
        } else {
            defaults?.removeObject(forKey: key)
        }
    }

    static var baseURL: String {
        get { string(Key.baseURL).trimmingCharacters(in: .whitespacesAndNewlines) }
        set { setString(newValue, for: Key.baseURL) }
    }

    static var token: String {
        get { string(Key.token).trimmingCharacters(in: .whitespacesAndNewlines) }
        set { setString(newValue, for: Key.token) }
    }

    static var hasAPIConfiguration: Bool {
        !baseURL.isEmpty && !token.isEmpty
    }

    static var tempUnit: String {
        get { string(Key.tempUnit).isEmpty ? "c" : string(Key.tempUnit) }
        set { setString(newValue, for: Key.tempUnit) }
    }

    static var windUnit: String {
        get { string(Key.windUnit).isEmpty ? "kmh" : string(Key.windUnit) }
        set { setString(newValue, for: Key.windUnit) }
    }

    static var refreshInterval: Double {
        get { double(Key.refreshInterval, defaultValue: 30) }
        set { setDouble(newValue, for: Key.refreshInterval) }
    }

    static var animationsEnabled: Bool {
        get { bool(Key.animationsEnabled, defaultValue: true) }
        set { setBool(newValue, for: Key.animationsEnabled) }
    }

    static var selectedCityName: String {
        get { string(Key.selectedCity) }
        set { setString(newValue, for: Key.selectedCity) }
    }

    static func savedCities() -> [SavedCity] {
        guard let data = data(Key.savedCities) else { return [] }
        return (try? JSONDecoder().decode([SavedCity].self, from: data)) ?? []
    }

    static func saveCities(_ cities: [SavedCity]) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let data = try? encoder.encode(cities)
        setData(data, for: Key.savedCities)
    }

    static func cacheWeather(json: Data) {
        setData(json, for: Key.weatherJSON)
        setDouble(Date().timeIntervalSince1970, for: Key.weatherTimestamp)
    }

    static func cachedWeatherJSON() -> Data? {
        data(Key.weatherJSON)
    }

    static func cachedWeatherTimestamp() -> Double {
        double(Key.weatherTimestamp, defaultValue: 0)
    }
}
