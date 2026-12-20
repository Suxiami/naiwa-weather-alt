//
//  WidgetBundle.swift
//  NaiwaWeatherWidget
//
//  @main WidgetBundle：汇总桌面组件（小 / 中 / 大）与锁屏组件（圆形 / 矩形 / 单行），共 6 个。
//

import SwiftUI
import WidgetKit

@main
struct NaiwaWeatherWidgetBundle: WidgetBundle {

    @WidgetBundleBuilder
    var body: some Widget {
        // 桌面组件
        SmallWeatherWidget()
        MediumWeatherWidget()
        LargeWeatherWidget()

        // 锁屏组件
        CircularLockScreenWidget()
        RectangularLockScreenWidget()
        InlineLockScreenWidget()
    }
}
