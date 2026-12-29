import SwiftUI
import WidgetKit

@main
struct NaiwaWeatherWidgetBundle: WidgetBundle {

    @WidgetBundleBuilder
    var body: some Widget {

        SmallWeatherWidget()
        MediumWeatherWidget()
        LargeWeatherWidget()

        CircularLockScreenWidget()
        RectangularLockScreenWidget()
        InlineLockScreenWidget()
    }
}
