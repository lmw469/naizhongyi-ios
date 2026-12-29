# 奶中医 iOS

奶中医 iOS 端（原生 SwiftUI，iOS 16+，仅 iPhone 竖屏）。功能对齐奶中医11（versionCode 11 / versionName 2.0）。

- 数据资产（与鸿蒙/安卓同一套）：`NaizhongyiIOS/Data/` 下 cards.json、cloze.json、compare.json、quiz.json、quick.json
- 云端构建（无需 Mac）：Codemagic 免费套餐（`mac_mini_m2`，500 分钟/月）；配置见 `codemagic.yaml`，工作流 `ios-unsigned`，产物 `NaizhongyiIOS-unsigned.ipa`（未签名）
- 安装到 iPhone（无 Mac、无付费开发者账号）：在 Windows 上用 Sideloadly / 爱思助手，以免费 Apple ID 对未签名 IPA 重签并安装（免费账号签名 7 天有效，到期重签；Windows 需装 iTunes 与 Apple Mobile Device 支持）
- 备用：GitHub Actions 工作流（`.github/workflows/ios.yml`），需要 GitHub macOS runner 可用时
- 本地（Mac）构建：`brew install xcodegen && xcodegen generate`，再用 Xcode 打开 `NaizhongyiIOS.xcodeproj`；`Info.plist` 由 XcodeGen 按 `project.yml` 生成

## 目录

```
NaizhongyiIOS/
  NaizhongyiApp.swift      入口
  Models.swift / Store.swift / Logic*.swift    数据模型、持久化、题库与复习逻辑
  Theme.swift / Components.swift              主题（浅色星露谷 / 深色液态玻璃）与公共控件
  LearnView.swift / QuizView.swift / ReviewView.swift / HerbView.swift / MineView.swift   四页 UI
  Data/*.json                                  数据资产
  Resources/Assets.xcassets/AppIcon.appiconset 应用图标
project.yml                  XcodeGen 工程定义（bundle id com.study.tcm，显示名 奶中医）
codemagic.yaml               Codemagic 云构建（未签名 IPA）
.github/workflows/ios.yml    GitHub Actions 备用云构建
```

## 版本

- Bundle display name：奶中医
- CFBundleShortVersionString：2.0
- CFBundleVersion：11
- Bundle ID：com.study.tcm
