# 部署与 CI 出包说明（奶娃天气 1.2）

本文件记录把工程推送到 GitHub 私有仓库、触发 Actions 构建并取回未签名 IPA 的完整步骤。
工程源码与 CI 工作流已就绪；以下命令在装有 Git 与 GitHub CLI（`gh`）的本机（macOS 推荐）执行。

## 1. 身份与仓库

- 建议仓库名：`naiwa-weather`；可见性：**Private**。
- 若账号下已存在同名仓库，不要重复创建：在本地把该仓库地址加为 `origin` 后直接推送即可。
- 接口地址与令牌只在 App 设置页填写，**不进入仓库、不写入任何源码或配置文件**。

## 2. 推送代码

在工程根目录（包含 `NaiwaWeather.xcodeproj` 的目录）执行：

```bash
# 登录 GitHub（浏览器授权，或粘贴 Personal Access Token）
gh auth login

# 新建私有仓库并推送（仓库不存在时）
gh repo create naiwa-weather --private --source=. --remote=origin --push

# 若仓库已存在，则改为：
# git remote add origin https://github.com/<你的账号>/naiwa-weather.git
# git push -u origin master
```

当前默认分支为 `master`；工作流同时监听 `main` 与 `master`，首次推送即触发构建。

## 3. GitHub Actions 构建

- 工作流：`.github/workflows/build.yml`
- Runner：`macos-14`（macOS + 预装 Xcode，无需本机提供证书）
- 触发：push 到 `main` / `master`，或 Actions 页面手动 `Run workflow`（`workflow_dispatch`）

执行阶段：

1. 检出代码；
2. `xcodebuild build` 无签名编译验证（`CODE_SIGNING_ALLOWED=NO`）；
3. `xcodebuild archive` 生成无签名 `.xcarchive`；
4. `xcodebuild -exportArchive` 按未签名导出选项导出 IPA；
5. 若第 4 步因缺少描述文件失败，工作流自动从 archive 内的 `.app` 组装 `Payload/` 兜底打包（Widget 扩展位于 `.app/PlugIns`，随包一起打包）；
6. 产物命名：`NaiwaWeather-1.2-unsigned.ipa`，上传为 artifact `NaiwaWeather-1.2-unsigned-ipa`。

## 4. 取回 IPA

- 运行记录：`https://github.com/<你的账号>/naiwa-weather/actions`
- 进入对应运行 → 页面底部 **Artifacts** → 下载 `NaiwaWeather-1.2-unsigned-ipa`；压缩包内即 `NaiwaWeather-1.2-unsigned.ipa`。
- 该 IPA **未签名**：不能直接安装真机、不能上架；需在自有 Mac 上用 Apple Developer 证书与描述文件重新签名（见 README 第 8 节）。

## 5. 常见阻塞点

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| `exportArchive` 报缺少 provisioning profile | 未签名导出仍被要求描述文件 | 工作流已有 `Payload/` 手动打包兜底步骤，会继续产出 IPA；无需配置证书 |
| 编译报 SwiftUI / WidgetKit API 错误 | 本地 Xcode 版本低于 iOS 17 SDK | 升级到 Xcode 15+；CI 使用 `macos-14` 预装 Xcode 15 |
| App Group  entitlement 校验失败 | 签名阶段缺少对应描述文件 | CI 全程 `CODE_SIGNING_ALLOWED=NO` 跳过签名；真机签名时再在开发者后台为两个 Target 开启同一 App Group |
| 推送被拒（403 / Authentication failed） | Git 凭据未配置 | `gh auth login` 后重试，或使用具备 `repo` 权限的 Personal Access Token |
