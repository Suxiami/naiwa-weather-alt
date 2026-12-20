//
//  NaiwaWeatherApp.swift
//  NaiwaWeather
//
//  @main App，注入 AppState（@StateObject）。
//  Widget 时间线刷新由 Widget Extension 自行管理，主 App 不引入 WidgetKit。
//

import SwiftUI

@main
struct NaiwaWeatherApp: App {

    @StateObject private var appState: AppState

    init() {
        _appState = StateObject(wrappedValue: AppState())
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(appState)
                .onAppear {
                    appState.requestLocation()
                    Task { await appState.refresh() }
                }
        }
    }
}
