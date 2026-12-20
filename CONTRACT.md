# 「奶娃天气」工程契约（所有实现必须严格遵守）

## 1. 标识与版本
- 主 App Bundle ID: `com.suxiami.naiwaweather`
- Widget Extension Bundle ID: `com.suxiami.naiwaweather.widget`
- App Group: `group.com.suxiami.naiwaweather`
- 版本号（MARKETING_VERSION / CFBundleShortVersionString）: `1.2`，Build `1`
- 工程名: `NaiwaWeather`；Widget Target 名: `NaiwaWeatherWidget`
- 纯 SwiftUI + WidgetKit + Foundation + CoreLocation + Charts（Swift Charts，系统框架，非第三方库）；**禁止任何第三方依赖**（无 SPM Package、无 CocoaPods、无 Carthage）。
- 最低部署目标 iOS 17.0。

## 2. 目录与文件清单（路径相对工程根 `NaiwaWeatherProject/`，文件名/路径不得增删改名）

### 主 App（`NaiwaWeather/`）
1. `App/NaiwaWeatherApp.swift` — `@main` App，注入 `AppState`，注册 Widget 刷新。
2. `App/AppState.swift` — ObservableObject：当前城市、收藏城市、天气数据、加载/错误状态、刷新逻辑、下拉刷新、触感反馈触发。
3. `Models/WeatherModels.swift` — 全部 Codable 模型（见第 3 节）。
4. `Networking/APIClient.swift` — 仅构造 `GET {baseURL}/weather?lat=&lon=`，请求头 `X-Api-Token`；不硬编码地址/令牌。
5. `Storage/AppGroupStore.swift` — App Group UserDefaults 读写：设置、缓存天气 JSON（供 Widget 读取）。
6. `Storage/CityStore.swift` — 收藏城市增删切换、持久化到 App Group。
7. `Utilities/Units.swift` — 温度（℃/℉）、风速（km/h、m/s、mph）换算与单位枚举。
8. `Utilities/Formatters.swift` — 时间/日期/湿度/风/概率格式化，时区来自天气数据 `timezone`。
9. `Utilities/Haptics.swift` — 轻触/选择/成功触感封装。
10. `Views/Root/MainTabView.swift` — 底部 Tab：天气 / 城市 / 设置。
11. `Views/Root/HomeView.swift` — 主页滚动栈：头部、预警、分钟降水、指标四宫格、温度曲线、逐小时、今明双卡、降温提醒、7 天横滑、7 天列表、日出日落罗盘生活指数、数据源状态；下拉刷新、入场动画。
12. `Views/Weather/CurrentWeatherHeader.swift` — 城市名、大温度、体感温度、最高/最低、共识票数徽章、定位按钮。
13. `Views/Weather/WeatherBackgroundView.swift` — 动态背景：雨丝/雪花/星空月亮/云朵飘移/阳光光晕/雷电；随 condition 与昼夜切换；夜间图标用月亮。
14. `Views/Cards/WarningCard.swift` — 预警卡列表。
15. `Views/Cards/MinutelyCard.swift` — 未来两小时分钟降水柱状图 + 摘要。
16. `Views/Cards/MetricGridCard.swift` — 四宫格：体感 / 风力阵风 / 湿度 / 空气质量；点击进详情。
17. `Views/Cards/DayCardPair.swift` — 今天 / 明天双卡。
18. `Views/Cards/CoolingAlertCard.swift` — 降温提醒卡（今明或未来 24h 温差下降阈值触发）。
19. `Views/Cards/DailyHorizontalCards.swift` — 7 天横滑卡，升降温标签（↑/↓/持平）。
20. `Views/Cards/DailyListTemperatureBars.swift` — 7 天列表 + 温度区间条（按当日高低温在全周范围内归一）。
21. `Views/Charts/TemperatureChartView.swift` — 逐小时温度折线 + 各源范围带（min–max band）+ 降雨概率柱；可拖动 scrub 显示选中时刻。
22. `Views/Charts/HourlyListView.swift` — 逐小时报表：温度折线/散点切换；空气 / 紫外线 / 风力 / 阵风色块行可开关；点击某小时弹出投票拆分。
23. `Views/Detail/MetricDetailView.swift` — 单指标详情页，带逐小时曲线（Charts LineMark）。
24. `Views/Detail/VoteBreakdownSheet.swift` — 投票拆分条形图（9 源）+ 各源 condition/temp/rainProb 明细。
25. `Views/Detail/SunMoonCompassView.swift` — 日出日落弧线 + 月相；风向罗盘。
26. `Views/Detail/LifeIndexGridView.swift` — 生活指数网格（穿衣、洗车、运动、紫外线、感冒、晾晒等，由天气派生）。
27. `Views/Detail/SourceStatusListView.swift` — 数据源状态列表（在线/离线、更新时间、备注）。
28. `Views/Cities/CitySearchView.swift` — 搜索添加城市、切换、删除；本地收藏列表。
29. `Views/Settings/SettingsView.swift` — 接口地址、令牌、温度单位、风速单位、刷新间隔、动效开关；底部版本号 1.2。
30. `Resources/Assets.xcassets/` — AppIcon 占位 Contents.json、AccentColor、背景渐变颜色集（可只放 Contents.json）。
31. `NaiwaWeather/Info.plist`（主 target）、`NaiwaWeather/NaiwaWeather.entitlements`（App Group）。

### Widget 扩展（`NaiwaWeatherWidget/`）
32. `NaiwaWeatherWidget/WidgetBundle.swift` — 汇总所有 Widget 的 `WidgetBundle`。
33. `NaiwaWeatherWidget/WidgetEntry.swift` — TimelineEntry 模型（缓存快照：城市、温度、condition、高低温、票数、更新时间、是否夜间）。
34. `NaiwaWeatherWidget/WidgetProvider.swift` — TimelineProvider，从 App Group 缓存读取；无缓存时占位快照。
35. `NaiwaWeatherWidget/SharedCacheReader.swift` — 解析 App Group UserDefaults 缓存 JSON（与主 App 写入结构一致）。
36. `NaiwaWeatherWidget/SmallMediumLargeWidgets.swift` — 小/中/大三种家族组件。
37. `NaiwaWeatherWidget/LockScreenWidgets.swift` — 锁屏：圆形（accessoryCircular）、矩形（accessoryRectangular）、单行（accessoryInline）。
38. `NaiwaWeatherWidget/Info.plist`、`NaiwaWeatherWidget/NaiwaWeatherWidget.entitlements`（App Group）。

### 工程与 CI（根目录）
39. `.github/workflows/build.yml` — macOS runner，xcodebuild 编译 + 导出**未签名** IPA，产物名带版本号 `NaiwaWeather-1.2-unsigned.ipa`。
40. `README.md` — 工程说明、Bundle ID、App Group、配置项、本地编译与签名说明、Widget 说明。
41. `NaiwaWeather.xcodeproj/project.pbxproj`（由集成阶段生成，源码作者不要手写 pbxproj）。

## 3. 数据模型（`Models/WeatherModels.swift`，字段名与接口 JSON 完全一致；全部 `Codable`，缺失字段给默认值，解码容错）

```
struct WeatherData: Codable, Identifiable {
    var id: String { location.name }
    let updatedAt: String
    let timezone: String
    let location: Location
    let current: CurrentWeather
    let hourly: [HourlyItem]
    let daily: [DailyItem]
    let warnings: [Warning]
    let minutelySummary: MinutelySummary?
    let sourceStatus: [SourceStatus]
}

struct Location: Codable { let name: String; let lat: Double?; let lon: Double?; let admin: String? }

struct SourceVote: Codable {
    let source: String      // 源名
    let condition: String
    let temp: Double
    let agrees: Bool?       // 是否与共识一致
}

struct SourceCondition: Codable {
    let source: String
    let condition: String
    let temp: Double
    let rainProb: Double?
}

struct CurrentWeather: Codable {
    let condition: String
    let temp: Double
    let feelsLike: Double
    let humidity: Double
    let windKmh: Double
    let votes: Int
    let voteDetail: [SourceVote]
    let sources: [SourceCondition]
}

struct HourlyItem: Codable {
    let time: String              // ISO 或 HH:mm，容错解析
    let condition: String
    let temp: Double
    let feelsLike: Double?
    let humidity: Double?
    let windKmh: Double?
    let gustKmh: Double?
    let rainProb: Double?
    let airQuality: String?       // 或 AQI 数值，接口若给数值用 Double?；此处统一 String? 展示
    let uvIndex: Double?
    let votes: Int?
    let voteDetail: [SourceVote]?
    let sources: [SourceCondition]?
}

struct DailyItem: Codable {
    let date: String
    let condition: String
    let tempHigh: Double
    let tempLow: Double
    let rainProb: Double?
    let windKmh: Double?
    let uvIndex: Double?
    let sunrise: String?
    let sunset: String?
    let moonPhase: String?
    let votes: Int?
    let voteDetail: [SourceVote]?
    let sources: [SourceCondition]?
}

struct Warning: Codable {
    let level: String
    let title: String
    let description: String
    let start: String?
    let end: String?
}

struct MinutelySummary: Codable {
    let summary: String?
    let bars: [MinuteBar]?
}

struct MinuteBar: Codable { let label: String; let precip: Double }

struct SourceStatus: Codable {
    let source: String
    let online: Bool
    let updatedAt: String?
    let note: String?
}
```

### 9 个数据源固定顺序（国内在前）
`和风, 彩云, GRAPES, 心知, ECMWF, GFS, ICON, GSM, MET`；投票条形图与明细按此顺序展示，缺失源排在末尾。

## 4. App Group 共享键名（`AppGroupStore` 统一常量，主 App 与 Widget 共用同一套字符串）
- `api.baseURL: String`
- `api.token: String`
- `settings.tempUnit: String`（`c` / `f`）
- `settings.windUnit: String`（`kmh` / `ms` / `mph`）
- `settings.refreshInterval: Double`（分钟）
- `settings.animationsEnabled: Bool`
- `cities.saved: Data`（收藏城市 JSON：name, lat, lon, admin）
- `city.selected: String`
- `cache.weatherJSON: Data`（最近一次成功响应完整 JSON，Widget 解析）
- `cache.weatherTimestamp: Double`（epoch 秒）

**代码中禁止出现任何接口地址或令牌字面量**；首次启动 baseURL/token 为空，请求时给出友好空配置提示，引导去设置页填写。

## 5. 接口约定
- `GET {baseURL}/weather?lat={lat}&lon={lon}`，Header `X-Api-Token: {token}`。
- `baseURL` 去掉尾部斜杠后拼接；响应为第 3 节 JSON；HTTP 错误与解码错误都映射为可读错误字符串。
- 定位：CoreLocation 获取当前经纬度；城市名优先用接口返回 `location.name`；定位失败时使用收藏城市。

## 6. 视图行为要点（对照需求 1–13）
1. 跟随定位显示城市名；大温度 + 体感醒目；最高/最低；共识票数徽章（`current.votes` / 9）。
2. 动态背景随 condition（晴/多云/阴/雨/雪/雷）与昼夜变化；夜间图标用月亮；动效受设置开关控制（关闭时静态渐变）。
3. 预警卡；分钟降水卡：未来两小时柱状图 + `minutelySummary.summary`。
4. 四宫格：体感、风力+阵风、湿度、空气质量；点击进入 `MetricDetailView` 逐小时曲线。
5. 温度曲线图：逐小时折线 + 各源范围带（sources/voteDetail 的 temp min–max）+ 降雨概率柱；scrub 拖动选中时刻。
6. 逐小时报表：温度折线/散点切换；空气、紫外线、风力、阵风色块行可开关（显示/隐藏）。
7. 今天/明天双卡；降温提醒卡；7 天横滑卡（升降温标签）；7 天列表温度条。
8. 日出日落弧线 + 月相；风向罗盘；生活指数网格；数据源状态列表。
9. 点逐小时条目或某一天 → 弹出 `VoteBreakdownSheet`：9 源条形图 + 明细。
10. 多城市：搜索添加、切换、删除；下拉刷新；触感反馈；卡片入场动画（渐入/上移交错）。
11. Widget：小/中/大 + 锁屏圆形/矩形/单行；读写同一 App Group 缓存。
12. 设置页：接口地址、令牌、温度/风速单位、刷新间隔、动效开关；底部版本号 `1.2`。

## 7. 代码风格
- 每个 Swift 文件单一职责；`import SwiftUI` / `import WidgetKit` / `import Foundation` 按需；不引入 Charts 之外的系统框架以外的第三方。
- 颜色/动画常量集中在视图内或 `WeatherBackgroundView`；避免 force unwrap；所有可选模型字段容错。
- Swift Charts（`import Charts`）用于曲线、范围带、柱状图、条形图。
- 中文界面文案；注释用中文。
