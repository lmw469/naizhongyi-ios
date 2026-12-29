# 奶中医 iOS

奶中医 iOS 端（原生 SwiftUI，iOS 16+，仅 iPhone 竖屏）。功能对齐奶中医12（versionCode 12 / versionName 2.1）。

## 下载与安装（无需 Mac）

- **TrollStore（巨魔）版（推荐，免费永久 + 应用内一键更新）**：Releases → `ios-v2.1-build12` → `NaizhongyiIOS.ipa`（已做 ad-hoc 签名）。安装与更新步骤见 [`TROLLSTORE_GUIDE.md`](TROLLSTORE_GUIDE.md)；应用内「我的 → 检查更新 → 下载更新」会通过 `apple-magnifier://` 唤起 TrollStore 安装新版（需 TrollStore 打开 URL Scheme Enabled）。

- Sideloadly/爱思助手备用：`NaizhongyiIOS.ipa` 也可用免费 Apple ID 自签安装（7 天需重签），步骤见 `iOS_INSTALL_GUIDE.md`
- 安装步骤见 [`iOS_INSTALL_GUIDE.md`](iOS_INSTALL_GUIDE.md)：Windows 上用 Sideloadly（或爱思助手）配合自己的免费 Apple ID 自签安装；免费账号 7 天需重签。
- Xcode 工程：Releases 里的 `NaizhongyiIOS.xcodeproj.zip`，或本机 Mac 上 `brew install xcodegen && xcodegen generate` 后打开 `NaizhongyiIOS.xcodeproj`。

## 云端构建（无 Mac）

- 主链路：**Codemagic**（免费 500 分钟/月 macOS M2），配置见 `codemagic.yaml`，工作流 `ios-unsigned`（XcodeGen 生成工程 → xcodebuild Release iphoneos 无签名构建 → 打包 `NaizhongyiIOS-unsigned.ipa`）。
- 备用：`.github/workflows/ios.yml`（GitHub Actions，`macos-15-intel`）。当前账号的 macOS runner 长期排队未启用，仅备将来使用。

## 目录

```
NaizhongyiIOS/
  NaizhongyiApp.swift          入口
  Models.swift                 数据模型
  AppStore.swift + Store+*.swift   状态、持久化、业务逻辑（对比/提要/习题/考试/复习/药典/我的/云同步）
  Theme.swift / Components.swift   主题（浅色星露谷 / 深色液态玻璃）与公共控件
  LearnView.swift / QuizView.swift / ExamViews.swift / ReviewView.swift / HerbView.swift / MineView.swift / MineSheets.swift / RootView.swift
  Data/*.json                  数据资产（cards 942 / cloze 62 / compare 38 / quiz 6467 题 / quick 21 章 208 组）
  Resources/Assets.xcassets    应用图标
project.yml                    XcodeGen 工程定义（bundle id com.study.tcm，显示名 奶中医）
codemagic.yaml                 Codemagic 云构建（未签名 IPA）
.github/workflows/ios.yml      GitHub Actions 备用云构建
```

## 版本

- Bundle display name：奶中医
- CFBundleShortVersionString：2.0
- CFBundleVersion：11
- Bundle ID：com.study.tcm
- 最低系统：iOS 16.0
