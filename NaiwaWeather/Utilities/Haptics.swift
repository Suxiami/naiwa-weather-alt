//
//  Haptics.swift
//  NaiwaWeather
//
//  轻触 / 选择 / 成功触感封装。
//

import SwiftUI

enum Haptics {

    /// 轻触反馈（按钮、卡片点击）。
    static func tap() {
        guard AppGroupStore.animationsEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    /// 选择反馈（分段、滚动选中）。
    static func selection() {
        guard AppGroupStore.animationsEnabled else { return }
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }

    /// 成功反馈（刷新完成、收藏成功）。
    static func success() {
        guard AppGroupStore.animationsEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    /// 错误反馈（请求失败）。
    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.error)
    }
}
