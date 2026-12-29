import Foundation
import CoreLocation
import SwiftUI

final class AppState: ObservableObject {

    @Published var cityStore: CityStore
    @Published var weather: WeatherData?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    @Published var tempUnit: TempUnit
    @Published var windUnit: WindUnit
    @Published var animationsEnabled: Bool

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

    var hasAPIConfiguration: Bool {
        AppGroupStore.hasAPIConfiguration
    }

    func refreshSettings() {
        tempUnit = TempUnit.stored()
        windUnit = WindUnit.stored()
        animationsEnabled = AppGroupStore.animationsEnabled
    }

    private func resolveCoordinate() -> (lat: Double, lon: Double)? {
        if let location = locationManager.lastLocation {
            return (location.coordinate.latitude, location.coordinate.longitude)
        }
        if let saved = cityStore.selected, let lat = saved.lat, let lon = saved.lon {
            return (lat, lon)
        }
        return nil
    }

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

            AppGroupStore.cacheWeather(json: result.rawData)
            Haptics.success()
        } catch {
            errorMessage = error.localizedDescription
            Haptics.error()
        }
    }

    func selectAndRefresh(_ city: SavedCity) async {
        cityStore.select(city)
        await refresh()
    }

    func requestLocation() {
        locationManager.request()
    }
}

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

    }
}
