//
//  AppState.swift
//  NaiwaWeather
//
//  ObservableObject：当前城市、收藏城市、天气数据、加载 / 错误状态、
//  刷新逻辑、下拉刷新、触感反馈触发。
//

import Foundation
import CoreLocation
import SwiftUI

final class AppState: ObservableObject {

    // MARK: - 对外状态

    @Published var cityStore: CityStore
    @Published var weather: WeatherData?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    // 设置项（发布后驱动视图刷新）
    @Published var tempUnit: TempUnit
    @Published var windUnit: WindUnit
    @Published var animationsEnabled: Bool

    /// 当前定位城市名（优先使用接口返回的 location.name）。
    @Published var locationName: String?

    private let api: APIClient
    private let locationManager: LocationManager

    init(api: APIClient = APIClient(), cityStore: CityStore = CityStore()) {
        self.api = api
        self.cityStore = cityStore
        self.tempUnit = TempUnit.stored()
        self.windUnit = WindUnit.stored()
        self.animationsEnabled = AppGroupStore.animationsEnabled
        self.locationManager = LocationManager()
    }

    // MARK: - 配置与设置

    var hasAPIConfiguration: Bool {
        AppGroupStore.hasAPIConfiguration
    }

    /// 重新从 App Group 读取设置项（设置页修改后调用）。
    func refreshSettings() {
        tempUnit = TempUnit.stored()
        windUnit = WindUnit.stored()
        animationsEnabled = AppGroupStore.animationsEnabled
    }

    // MARK: - 坐标解析

    /// 优先当前定位；定位不可用时使用选中的收藏城市坐标。
    private func resolveCoordinate() -> (lat: Double, lon: Double)? {
        if let location = locationManager.lastLocation {
            return (location.coordinate.latitude, location.coordinate.longitude)
        }
        if let saved = cityStore.selected, let lat = saved.lat, let lon = saved.lon {
            return (lat, lon)
        }
        return nil
    }

    // MARK: - 刷新

    /// 下拉刷新 / 手动刷新入口。
    func refresh() async {
        guard !isLoading else { return }
        refreshSettings()
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        guard let coordinate = resolveCoordinate() else {
            errorMessage = "暂无可定位的城市，请先在「城市」页添加收藏城市，或开启定位权限。"
            Haptics.error()
            return
        }

        do {
            let result = try await api.fetchWeather(lat: coordinate.lat, lon: coordinate.lon)
            weather = result.weather
            locationName = result.weather.location.name
            // 最近成功响应原始 JSON 写入 App Group 缓存，供 Widget 读取。
            AppGroupStore.cacheWeather(json: result.rawData)
            Haptics.success()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.error()
        }
    }

    /// 切换到指定收藏城市后刷新。
    func selectAndRefresh(_ city: SavedCity) async {
        cityStore.select(city)
        await refresh()
    }

    // MARK: - 定位权限

    func requestLocation() {
        locationManager.request()
    }
}

// MARK: - 定位管理器封装

private final class LocationManager: NSObject, CLLocationManagerDelegate {

    private let manager = CLLocationManager()
    var lastLocation: CLLocation?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
    }

    func request() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            manager.requestLocation()
        default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        lastLocation = locations.last
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // 定位失败时由 AppState 回退到收藏城市，这里不抛出界面错误。
    }
}
