//
//  MainTabView.swift
//  NaiwaWeather
//
//  底部 Tab：天气 / 城市 / 设置。
//

import SwiftUI

struct MainTabView: View {

    @EnvironmentObject private var appState: AppState

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("天气", systemImage: "cloud.sun.fill") }

            CitySearchView()
                .tabItem { Label("城市", systemImage: "mappin.and.ellipse") }

            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape.fill") }
        }
        .tint(.accentColor)
    }
}

#Preview {
    MainTabView()
        .environmentObject(AppState())
}
