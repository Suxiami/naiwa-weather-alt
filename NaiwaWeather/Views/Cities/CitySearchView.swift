//
//  CitySearchView.swift
//  NaiwaWeather
//
//  搜索添加城市、切换、删除；本地收藏列表。
//

import SwiftUI

struct CitySearchView: View {

    @EnvironmentObject private var appState: AppState

    @State private var query: String = ""
    @State private var showAdd: Bool = false

    private var cities: [SavedCity] { appState.cityStore.saved }

    private var filtered: [SavedCity] {
        guard !query.isEmpty else { return cities }
        return cities.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || ($0.admin ?? "").localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section("收藏城市") {
                    ForEach(filtered) { city in
                        CityRow(
                            city: city,
                            isSelected: appState.cityStore.selectedName == city.name
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            Task { await appState.selectAndRefresh(city) }
                            Haptics.tap()
                        }
                    }
                    .onDelete(perform: delete)
                }
            }
            .searchable(text: $query, prompt: "搜索城市")
            .navigationTitle("城市")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAdd = true
                        Haptics.tap()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAdd) {
                AddCitySheet { city in
                    appState.cityStore.add(city)
                }
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        offsets.map { filtered[$0] }.forEach { appState.cityStore.remove($0) }
        Haptics.success()
    }
}

// MARK: - 城市行

private struct CityRow: View {

    let city: SavedCity
    let isSelected: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: isSelected ? "location.fill" : "mappin")
                .foregroundStyle(isSelected ? Color.accentColor : Color.secondary)
            VStack(alignment: .leading, spacing: 2) {
                Text(city.name)
                    .font(.subheadline)
                if let admin = city.admin, !admin.isEmpty {
                    Text(admin)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            if isSelected {
                Image(systemName: "checkmark")
                    .foregroundStyle(Color.accentColor)
            }
        }
    }
}

// MARK: - 添加城市表单

private struct AddCitySheet: View {

    @Environment(\.dismiss) private var dismiss

    let onAdd: (SavedCity) -> Void

    @State private var name: String = ""
    @State private var latText: String = ""
    @State private var lonText: String = ""
    @State private var admin: String = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("城市名称", text: $name)
                TextField("所属地区（可选）", text: $admin)
                TextField("纬度（可选）", text: $latText)
                    .keyboardType(.numbersAndPunctuation)
                TextField("经度（可选）", text: $lonText)
                    .keyboardType(.numbersAndPunctuation)
            }
            .navigationTitle("添加城市")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        let lat = Double(latText)
                        let lon = Double(lonText)
                        let city = SavedCity(name: name, lat: lat, lon: lon, admin: admin)
                        onAdd(city)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
