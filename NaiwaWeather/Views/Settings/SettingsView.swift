//
//  SettingsView.swift
//  NaiwaWeather
//
//  接口地址、令牌、温度 / 风速单位、刷新间隔、动效开关；底部版本号 1.2。
//

import SwiftUI

struct SettingsView: View {

    @EnvironmentObject private var appState: AppState

    @State private var baseURL: String = AppGroupStore.baseURL
    @State private var token: String = AppGroupStore.token
    @State private var tempUnit: TempUnit = TempUnit.stored()
    @State private var windUnit: WindUnit = WindUnit.stored()
    @State private var refreshInterval: Double = AppGroupStore.refreshInterval
    @State private var animations: Bool = AppGroupStore.animationsEnabled

    var body: some View {
        NavigationStack {
            Form {
                Section("接口配置") {
                    TextField("接口地址", text: $baseURL)
                        .keyboardType(.URL)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    SecureField("访问令牌", text: $token)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }

                Section("单位") {
                    Picker("温度单位", selection: $tempUnit) {
                        ForEach(TempUnit.allCases) { unit in
                            Text(unit.displayName).tag(unit)
                        }
                    }
                    Picker("风速单位", selection: $windUnit) {
                        ForEach(WindUnit.allCases) { unit in
                            Text(unit.displayName).tag(unit)
                        }
                    }
                }

                Section("偏好") {
                    Stepper(
                        "刷新间隔 \(Int(refreshInterval)) 分钟",
                        value: $refreshInterval,
                        in: 5...120,
                        step: 5
                    )
                    Toggle("界面动效", isOn: $animations)
                }

                Section {
                    Text("奶娃天气 1.2 (1)")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("设置")
            .onChange(of: baseURL) { _, newValue in persist() }
            .onChange(of: token) { _, newValue in persist() }
            .onChange(of: tempUnit) { _, _ in persist() }
            .onChange(of: windUnit) { _, _ in persist() }
            .onChange(of: refreshInterval) { _, _ in persist() }
            .onChange(of: animations) { _, _ in persist() }
        }
    }

    /// 写入 App Group，并通知 AppState 刷新发布的设置项。
    private func persist() {
        AppGroupStore.baseURL = baseURL
        AppGroupStore.token = token
        AppGroupStore.tempUnit = tempUnit.rawValue
        AppGroupStore.windUnit = windUnit.rawValue
        AppGroupStore.refreshInterval = refreshInterval
        AppGroupStore.animationsEnabled = animations
        appState.refreshSettings()
    }
}
