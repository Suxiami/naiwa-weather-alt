//
//  WeatherBackgroundView.swift
//  NaiwaWeather
//
//  动态背景：雨丝 / 雪花 / 星空月亮 / 云朵飘移 / 阳光光晕 / 雷电；
//  随 condition 与昼夜切换；夜间图标用月亮；动效受设置开关控制。
//  同时提供通用卡片容器与天气条件分类。
//

import SwiftUI

// MARK: - 天气条件分类

enum WeatherCategory {
    case clearDay, clearNight, cloudy, overcast, rain, snow, thunder

    static func classify(_ condition: String, isNight: Bool) -> WeatherCategory {
        if condition.contains("雷") { return .thunder }
        if condition.contains("雪") { return .snow }
        if condition.contains("雨") { return .rain }
        if condition.contains("阴") { return .overcast }
        if condition.contains("云") { return .cloudy }
        if condition.contains("晴") || condition.contains("Clear") || condition.contains("Sun") {
            return isNight ? .clearNight : .clearDay
        }
        return isNight ? .clearNight : .cloudy
    }

    /// SF Symbol 图标。
    var iconName: String {
        switch self {
        case .clearDay: return "sun.max.fill"
        case .clearNight: return "moon.stars.fill"
        case .cloudy: return "cloud.fill"
        case .overcast: return "cloud.rain.fill"
        case .rain: return "cloud.rain.fill"
        case .snow: return "cloud.snow.fill"
        case .thunder: return "cloud.bolt.rain.fill"
        }
    }
}

struct WeatherBackgroundView: View {

    let weather: WeatherData?

    private var condition: String { weather?.current.condition ?? "" }
    private var isNight: Bool { Self.isNight(weather: weather) }
    private var category: WeatherCategory { .classify(condition, isNight: isNight) }
    private var animationsEnabled: Bool { AppGroupStore.animationsEnabled }

    var body: some View {
        ZStack {
            baseGradient
            switch category {
            case .clearDay: SunGlowLayer(enabled: animationsEnabled)
            case .clearNight: StarMoonLayer(enabled: animationsEnabled)
            case .cloudy, .overcast: CloudDriftLayer(enabled: animationsEnabled)
            case .rain: RainLayer(enabled: animationsEnabled)
            case .snow: SnowLayer(enabled: animationsEnabled)
            case .thunder:
                RainLayer(enabled: animationsEnabled)
                LightningFlashLayer(enabled: animationsEnabled)
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - 昼夜判断

    static func isNight(weather: WeatherData?) -> Bool {
        guard let weather else { return false }
        let now = Date()
        if let today = weather.daily.first,
           let sunrise = Formatters.parseDate(today.sunrise),
           let sunset = Formatters.parseDate(today.sunset) {
            return now < sunrise || now > sunset
        }
        let hour = Calendar.current.component(.hour, from: now)
        return hour < 6 || hour >= 19
    }

    // MARK: - 基础渐变

    private var baseGradient: LinearGradient {
        let colors: [Color]
        switch category {
        case .clearDay: colors = [Color(red: 0.30, green: 0.58, blue: 0.92), Color(red: 0.66, green: 0.82, blue: 0.98)]
        case .clearNight: colors = [Color(red: 0.08, green: 0.12, blue: 0.28), Color(red: 0.20, green: 0.26, blue: 0.44)]
        case .cloudy: colors = [Color(red: 0.42, green: 0.52, blue: 0.64), Color(red: 0.66, green: 0.72, blue: 0.80)]
        case .overcast: colors = [Color(red: 0.36, green: 0.40, blue: 0.46), Color(red: 0.58, green: 0.62, blue: 0.68)]
        case .rain: colors = [Color(red: 0.24, green: 0.32, blue: 0.44), Color(red: 0.44, green: 0.52, blue: 0.62)]
        case .snow: colors = [Color(red: 0.46, green: 0.54, blue: 0.66), Color(red: 0.78, green: 0.84, blue: 0.92)]
        case .thunder: colors = [Color(red: 0.16, green: 0.18, blue: 0.28), Color(red: 0.32, green: 0.34, blue: 0.44)]
        }
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }
}

// MARK: - 通用卡片容器

struct WeatherCard<Content: View>: View {

    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(16)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(.white.opacity(0.12), lineWidth: 1)
            )
    }
}

// MARK: - 背景动效层（私有）

private struct SunGlowLayer: View {
    let enabled: Bool
    @State private var pulse: Bool = false

    var body: some View {
        Circle()
            .fill(RadialGradient(colors: [.yellow.opacity(0.35), .clear], center: .center, startRadius: 20, endRadius: 180))
            .frame(width: 320, height: 320)
            .position(x: 280, y: 120)
            .scaleEffect(pulse ? 1.08 : 1.0)
            .onAppear {
                guard enabled else { return }
                withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) { pulse = true }
            }
    }
}

private struct StarMoonLayer: View {
    let enabled: Bool
    @State private var twinkle: Bool = false

    private let stars: [CGPoint] = [
        CGPoint(x: 0.15, y: 0.12), CGPoint(x: 0.32, y: 0.22), CGPoint(x: 0.55, y: 0.08),
        CGPoint(x: 0.72, y: 0.18), CGPoint(x: 0.85, y: 0.30), CGPoint(x: 0.22, y: 0.34)
    ]

    var body: some View {
        ZStack {
            ForEach(Array(stars.enumerated()), id: \.offset) { _, point in
                Circle()
                    .fill(.white.opacity(twinkle ? 0.9 : 0.4))
                    .frame(width: 3, height: 3)
                    .position(x: point.x * UIScreen.main.bounds.width, y: point.y * UIScreen.main.bounds.height)
            }
            Image(systemName: "moon.fill")
                .font(.system(size: 44))
                .foregroundStyle(.yellow.opacity(0.85))
                .position(x: 300, y: 110)
        }
        .onAppear {
            guard enabled else { return }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) { twinkle = true }
        }
    }
}

private struct CloudDriftLayer: View {
    let enabled: Bool
    @State private var offset: CGFloat = -200

    var body: some View {
        ZStack {
            ForEach(0..<3) { index in
                Image(systemName: "cloud.fill")
                    .font(.system(size: 70 + CGFloat(index * 20)))
                    .foregroundStyle(.white.opacity(0.25))
                    .offset(x: offset + CGFloat(index * 160), y: 80 + CGFloat(index * 90))
            }
        }
        .onAppear {
            guard enabled else { return }
            withAnimation(.linear(duration: 24).repeatForever(autoreverses: false)) { offset = 420 }
        }
    }
}

private struct RainLayer: View {
    let enabled: Bool
    @State private var drop: Bool = false

    var body: some View {
        GeometryReader { proxy in
            ForEach(0..<18) { index in
                let x = CGFloat(index) / 18 * proxy.size.width
                Rectangle()
                    .fill(.white.opacity(0.35))
                    .frame(width: 1.5, height: 18)
                    .position(x: x, y: drop ? proxy.size.height + 20 : -20)
                    .animation(.linear(duration: 1.1 + Double(index % 4) * 0.2).repeatForever(autoreverses: false), value: drop)
            }
        }
        .onAppear {
            guard enabled else { return }
            drop = true
        }
    }
}

private struct SnowLayer: View {
    let enabled: Bool
    @State private var fall: Bool = false

    var body: some View {
        GeometryReader { proxy in
            ForEach(0..<16) { index in
                let x = CGFloat(index) / 16 * proxy.size.width
                Circle()
                    .fill(.white.opacity(0.7))
                    .frame(width: 6, height: 6)
                    .position(x: x, y: fall ? proxy.size.height + 10 : -10)
                    .animation(.linear(duration: 4 + Double(index % 5)).repeatForever(autoreverses: false), value: fall)
            }
        }
        .onAppear {
            guard enabled else { return }
            fall = true
        }
    }
}

private struct LightningFlashLayer: View {
    let enabled: Bool
    @State private var flash: Bool = false

    var body: some View {
        Color.white.opacity(flash ? 0.25 : 0)
            .onAppear {
                guard enabled else { return }
                Timer.scheduledTimer(withTimeInterval: 4, repeats: true) { _ in
                    withAnimation(.easeInOut(duration: 0.1).repeatCount(2, autoreverses: true)) { flash.toggle() }
                }
            }
    }
}
