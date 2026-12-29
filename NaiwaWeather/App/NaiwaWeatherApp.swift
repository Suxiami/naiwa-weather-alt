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
