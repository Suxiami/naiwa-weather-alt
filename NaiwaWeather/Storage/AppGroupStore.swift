//
//  AppGroupStore.swift
//  NaiwaWeather
//
//  App Group UserDefaults 统一读写：设置、收藏城市、天气缓存 JSON（供 Widget 读取）。
//  键名严格使用契约第 4 节常量；源码中不出现任何接口地址或令牌字面量。
//

import Foundation

enum AppGroupStore {

    // MARK: - 共享容器

    /// App Group 标识，与 entitlements 保持一致。
    static let groupIdentifier = "group.com.suxiami.naiwaweather"

    private static let defaults: UserDefaults? = UserDefaults(suiteName: groupIdentifier)

    // MARK: - 契约第 4 节键名常量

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

    // MARK: - 基础读写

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

    // MARK: - 接口配置（地址 / 令牌，仅从 App Group 读取）

    static var baseURL: String {
        get { string(Key.baseURL).trimmingCharacters(in: .whitespacesAndNewlines) }
        set { setString(newValue, for: Key.baseURL) }
    }

    static var token: String {
        get { string(Key.token).trimmingCharacters(in: .whitespacesAndNewlines) }
        set { setString(newValue, for: Key.token) }
    }

    /// 是否已完成接口基础配置。
    static var hasAPIConfiguration: Bool {
        !baseURL.isEmpty && !token.isEmpty
    }

    // MARK: - 设置项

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

    // MARK: - 收藏城市持久化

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

    // MARK: - 天气缓存（Widget 读取）

    /// 把最近成功响应的原始 JSON Data 写入缓存，并记录时间戳（epoch 秒）。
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
