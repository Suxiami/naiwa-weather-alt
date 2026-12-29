import Foundation

enum TempUnit: String, CaseIterable, Identifiable {
    case celsius = "c"
    case fahrenheit = "f"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .celsius: return "℃"
        case .fahrenheit: return "℉"
        }
    }

    var displayName: String {
        switch self {
        case .celsius: return "摄氏度"
        case .fahrenheit: return "华氏度"
        }
    }

    func convert(celsius: Double) -> Double {
        switch self {
        case .celsius: return celsius
        case .fahrenheit: return celsius * 9 / 5 + 32
        }
    }

    static func stored() -> TempUnit {
        TempUnit(rawValue: AppGroupStore.tempUnit) ?? .celsius
    }
}

enum WindUnit: String, CaseIterable, Identifiable {
    case kmh = "kmh"
    case ms = "ms"
    case mph = "mph"

    var id: String { rawValue }

    var symbol: String {
        switch self {
        case .kmh: return "km/h"
        case .ms: return "m/s"
        case .mph: return "mph"
        }
    }

    var displayName: String {
        switch self {
        case .kmh: return "千米每小时"
        case .ms: return "米每秒"
        case .mph: return "英里每小时"
        }
    }

    func convert(kmh: Double) -> Double {
        switch self {
        case .kmh: return kmh
        case .ms: return kmh / 3.6
        case .mph: return kmh * 0.621371
        }
    }

    static func stored() -> WindUnit {
        WindUnit(rawValue: AppGroupStore.windUnit) ?? .kmh
    }
}
