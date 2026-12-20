# 奶娃天气（NaiwaWeather）

纯 SwiftUI + WidgetKit 的 iOS 17 天气应用，附带桌面小组件与锁屏小组件。Widget 只读取主 App 写入的 App Group 本地缓存，不发起网络请求；接口地址与令牌在 App 设置页填写，不写入代码。

## 1. 工程概览

| 项目 | 值 |
| --- | --- |
| 工程名 | `NaiwaWeather` |
| 主 App Bundle ID | `com.suxiami.naiwaweather` |
| Widget Extension Bundle ID | `com.suxiami.naiwaweather.widget` |
| App Group | `group.com.suxiami.naiwaweather` |
| 版本号（Marketing） | `1.2` |
| Build | `1` |
| 最低部署目标 | iOS 17.0 |
| 依赖 | 纯系统框架：SwiftUI、WidgetKit、Foundation、CoreLocation、Charts；**无第三方库**（无 SPM / CocoaPods / Carthage） |

## 2. 目录结构

```
NaiwaWeatherProject/
├── CONTRACT.md                         # 工程契约（标识、模型、共享键名、视图行为）
├── README.md                          # 本说明
├── NaiwaWeather/                       # 主 App（由对应模块实现）
│   ├── App/
│   ├── Models/
│   ├── Networking/
│   ├── Storage/
│   ├── Utilities/
│   ├── Views/
│   └── Resources/
├── NaiwaWeatherWidget/                 # Widget 扩展（本模块交付）
│   ├── WidgetBundle.swift              # @main WidgetBundle，汇总 6 个组件
│   ├── WidgetEntry.swift               # TimelineEntry 快照模型
│   ├── WidgetProvider.swift            # TimelineProvider（placeholder / getSnapshot / getTimeline）
│   ├── SharedCacheReader.swift         # App Group UserDefaults 缓存解析 + 轻量 Codable 模型
│   ├── SmallMediumLargeWidgets.swift   # systemSmall / systemMedium / systemLarge 桌面组件
│   ├── LockScreenWidgets.swift         # accessoryCircular / accessoryRectangular / accessoryInline 锁屏组件
│   ├── Info.plist                       # Widget 扩展标识与 NSExtension 配置
│   └── NaiwaWeatherWidget.entitlements # App Group 权限
└── .github/
    └── workflows/
        └── build.yml                   # GitHub Actions：编译并导出未签名 IPA
```

## 3. 共享缓存与键名（契约第 4 节）

Widget 从 App Group `group.com.suxiami.naiwaweather` 的 `UserDefaults(suiteName:)` 读取：

| 键名 | 类型 | 说明 |
| --- | --- | --- |
| `cache.weatherJSON` | `Data` | 最近一次成功响应的完整天气 JSON，Widget 解码为 `CachedWeatherData` |
| `cache.weatherTimestamp` | `Double` | 缓存写入时间，epoch 秒；超过 1 小时视为过期，Widget 展示占位条目 |
| `settings.tempUnit` | `String` | `c`（摄氏度）/ `f`（华氏度），Widget 据此换算温度与单位字符串 |

> Widget 源码中**不出现**任何接口地址、路径或令牌字面量；网络请求仅由主 App 的 `APIClient` 在设置页配置后发起。

## 4. 接口配置（在 App 设置页填写，勿写入代码）

- `baseURL`：服务端根地址（去掉尾部斜杠后拼接 `/weather?lat=&lon=`）。
- `token`：请求头 `X-Api-Token` 的值。
- 温度单位、风速单位、刷新间隔、动效开关等设置同样保存在 App Group，供主 App 与 Widget 共享。

首次启动 `baseURL` / `token` 为空时，主 App 给出友好空配置提示，引导进入设置页填写。

## 5. 本地 Xcode 打开与编译步骤

> 需要 macOS + Xcode 15 或更高版本；仓库内已包含 `NaiwaWeather.xcodeproj`（含共享 Scheme `NaiwaWeather`）。

1. 在本地 Mac 上用 Xcode 打开 `NaiwaWeather.xcodeproj`（集成阶段生成）。
2. 确认主 App Target 与 `NaiwaWeatherWidget` Target：
   - 主 App：Bundle ID `com.suxiami.naiwaweather`；
   - Widget：Bundle ID `com.suxiami.naiwaweather.widget`；
   - 两者开启同一 App Group `group.com.suxiami.naiwaweather`，使用同一开发团队。
3. 选择 Scheme `NaiwaWeather`，目标选模拟器或真机。
4. `Product → Build`（⌘B）编译；`Product → Archive` 生成归档。
5. 在模拟器运行主 App，完成定位 / 城市选择并刷新天气；回主屏长按即可添加桌面组件；锁屏组件在锁屏小组件编辑页选择。

## 6. Widget 家族说明

### 桌面组件（WidgetKit 系统家族）

| 组件 | Family | 布局要点 |
| --- | --- | --- |
| `SmallWeatherWidget` | `systemSmall` | 城市名 + 当前温度 + 天气状况 + 体感温度 |
| `MediumWeatherWidget` | `systemMedium` | 温度 + 高低温 + 共识票数 + 简要逐小时（前 4 条） |
| `LargeWeatherWidget` | `systemLarge` | 高低温 + 票数 + 更新时间 + 多源概况网格 |

### 锁屏组件（遵循锁屏单色 / 模板着色规范）

| 组件 | Family | 布局要点 |
| --- | --- | --- |
| `CircularLockScreenWidget` | `accessoryCircular` | 状况图标 + 温度 |
| `RectangularLockScreenWidget` | `accessoryRectangular` | 城市、温度、高低温、共识票数 |
| `InlineLockScreenWidget` | `accessoryInline` | 单行文字：城市 + 温度 + 状况 |

刷新策略：`TimelineProvider` 按小时调度下一次刷新；缓存缺失、解码失败或过期时返回占位条目，提示用户下拉主 App 刷新。

## 7. GitHub Actions 产物说明

工作流：`.github/workflows/build.yml`

- 触发方式：`push`（main / master 分支）与 `workflow_dispatch`（手动触发）。
- Runner：`macos-14`。
- 步骤：检出代码 → 无签名编译验证 → 无签名 Archive → 不签名导出选项 → `exportArchive` 导出 IPA；若导出步骤因无描述文件失败，工作流自动从 archive 的 `.app` 组装 `Payload/` 兜底打包 → 产物命名 `NaiwaWeather-1.2-unsigned.ipa` → `actions/upload-artifact` 上传。
- 导出参数：`CODE_SIGNING_ALLOWED=NO`、`CODE_SIGN_IDENTITY="-"`、`PROVISIONING_PROFILE_SPECIFIER=""`，不绑定描述文件。

在 Actions 运行完成后，从该次运行的 Artifacts 中下载 IPA。

## 8. 未签名 IPA 的自行签名说明

CI 产物是**未签名**归档，不能直接安装真机或上架；请在自有 Mac 上完成签名：

1. 准备有效的 Apple Developer 签名证书（开发或发布）与对应描述文件。
2. 在 Xcode → Target → `Signing & Capabilities`：
   - 主 App 与 Widget 扩展使用同一 Team；
   - 确认 App Group `group.com.suxiami.naiwaweather` 在开发者账号中已创建并勾选；
   - 描述文件覆盖主 App 与 Widget 两个 Target。
3. 重新 `Product → Archive`，在 Organizer 中选择签名后的描述文件，导出 Development / Release 签名 IPA。
4. 真机调试可使用个人团队或免费开发者账号完成开发签名；上架 App Store 需使用发布证书与 App Store 描述文件。

## 9. 依赖与框架边界

- 允许 import：`SwiftUI`、`WidgetKit`、`Foundation`、`Charts`（主 App 使用；Widget 侧仅按需使用前三者）。
- 禁止引入任何第三方包；不包含 Podfile、Package.resolved、Cartfile 等依赖清单。
