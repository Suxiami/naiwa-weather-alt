//
//  CoolingAlertCard.swift
//  NaiwaWeather
//
//  降温提醒卡：今明温差下降达到阈值时触发。
//

import SwiftUI

struct CoolingAlertCard: View {

    let weather: WeatherData

    /// 降温阈值（℃）：最高温下降超过该值触发提醒。
    private let threshold: Double = 6

    private var today: DailyItem? { weather.daily.first }
    private var tomorrow: DailyItem? {
        guard weather.daily.count > 1 else { return nil }
        return weather.daily[1]
    }

    /// 今日到明日最高温下降幅度。
    private var highDrop: Double {
        guard let today, let tomorrow else { return 0 }
        return today.tempHigh - tomorrow.tempHigh
    }

    /// 最低温下降幅度。
    private var lowDrop: Double {
        guard let today, let tomorrow else { return 0 }
        return today.tempLow - tomorrow.tempLow
    }

    private var triggered: Bool {
        highDrop >= threshold || lowDrop >= threshold
    }

    var body: some View {
        if triggered {
            WeatherCard {
                HStack(spacing: 12) {
                    Image(systemName: "thermometer.snowflake")
                        .font(.title2)
                        .foregroundStyle(.cyan)
                    VStack(alignment: .leading, spacing: 4) {
                        Text("降温提醒")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(message)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                }
            }
        }
    }

    private var message: String {
        if highDrop >= threshold {
            return "明天最高温下降约 \(Int(highDrop.rounded()))℃，注意添衣保暖。"
        }
        return "明天气温下降约 \(Int(lowDrop.rounded()))℃，出门记得保暖。"
    }
}
