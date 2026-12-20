//
//  CityStore.swift
//  NaiwaWeather
//
//  收藏城市增删切换，持久化到 App Group。
//

import Foundation

final class CityStore: ObservableObject {

    @Published private(set) var saved: [SavedCity]
    @Published var selectedName: String {
        didSet { AppGroupStore.selectedCityName = selectedName }
    }

    init() {
        let cities = AppGroupStore.savedCities()
        saved = cities
        let stored = AppGroupStore.selectedCityName
        if cities.contains(where: { $0.name == stored }) {
            selectedName = stored
        } else {
            selectedName = cities.first?.name ?? ""
        }
    }

    // MARK: - 城市操作

    func add(_ city: SavedCity) {
        guard !saved.contains(where: { $0.name == city.name }) else {
            selectedName = city.name
            return
        }
        saved.append(city)
        persist()
        if selectedName.isEmpty { selectedName = city.name }
    }

    func remove(_ city: SavedCity) {
        saved.removeAll { $0.name == city.name }
        persist()
        if selectedName == city.name {
            selectedName = saved.first?.name ?? ""
        }
    }

    func select(_ city: SavedCity) {
        selectedName = city.name
    }

    /// 当前选中的收藏城市；无收藏时返回 nil。
    var selected: SavedCity? {
        saved.first { $0.name == selectedName }
    }

    // MARK: - 持久化

    private func persist() {
        AppGroupStore.saveCities(saved)
    }
}
