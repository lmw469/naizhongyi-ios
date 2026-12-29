# 奶中医 iOS · 巨魔（TrollStore）安装与更新说明

> 适用：装有 TrollStore（巨魔）的 iPhone。免费、永久（不掉签、不过期）、应用内一键更新。
> 安装包：`NaizhongyiIOS.ipa`（ad-hoc 签名，1,713,670 字节，SHA-256 `3DCD1E0FF80F9A76DFD8A8CB858BA2CFEF801371793B321D7909B1BC962FF42F`）
> 本应用版本：2.0（build 11），Bundle ID `com.study.tcm`，显示名「奶中医」。

## 第 0 步：先确认同学的 iPhone 能不能用巨魔（最关键）

TrollStore 利用系统签名校验漏洞，**只支持特定 iOS 版本**（截至 2026-12，以巨魔社区/ios.cfw.guide 为准）：

| iOS 版本 | 巨魔 | 说明 |
|---|---|---|
| 14.0 beta 2 – 16.6.1 | ✅ 支持 | 黄金区间，多数机型可手机端安装（TrollInstallerX），部分要电脑辅助 |
| 16.7 RC（版本号 20H18） | ✅ 支持 | 仅 RC 测试版，不是 16.7 正式版 |
| 17.0 | ✅ 支持 | 需要电脑辅助（TrollRestore 等） |
| 26.6.1（版本号 23G82） | ✅ 支持 | 需通过 AltStore/SideStore 侧载辅助 IPA 安装（要电脑+Apple ID 一次） |
| 27.0 RC – 27.x（24A–24Z） | ✅ 支持 | 同上 |
| 16.7 正式版 / 16.7.x / 17.0.1 – 26.x（除 26.6.1）/ 18.x 等 | ❌ 不支持 | 漏洞已修复，只能走侧载/TestFlight/PWA |

**怎么查**：iPhone → 设置 → 通用 → 关于本机 → 看「软件版本」和「型号名称」。
如果系统已自动升级到 17.0.1 以上（绝大多数人的手机会这样），巨魔就用不了。

## 第 1 步：给同学的 iPhone 装 TrollStore（手机装不了则找一台 Windows 电脑辅助一次）

按机型和 iOS 版本选择工具，官方指引：<https://ios.cfw.guide/installing-trollstore>

- iOS 14.0 – 16.6.1：多为手机端 **TrollInstallerX**（把工具 IPA 用爱思助手/Sideloadly 签名装上，再在手机里一键装巨魔）；部分机型/版本要 **TrollRestore**（需电脑）
- iOS 16.7 RC / 17.0：**TrollRestore**（需电脑，iTunes + 数据线）
- iOS 26.6.1（23G82）/ 27.0 RC–27.x：通过 **AltStore/SideStore** 侧载辅助 IPA 来装巨魔（需电脑 + Apple ID 一次）
- 具体步骤按 ios.cfw.guide 选到对应系统和机型照做；装好后桌面出现「TrollStore」图标

## 第 2 步：打开 TrollStore 的 URL Scheme（必须）

打开 **TrollStore** → 右下角 **Settings（设置）** → 打开 **URL Scheme Enabled**。
不打开的话，App 内的「检查更新→下载更新」没法自动唤起 TrollStore。

## 第 3 步：安装「奶中医」（第一次）

前提：你已把 `NaizhongyiIOS.ipa` 上传到 Gitee 的 v2.0 Release（见文末“发布者步骤”）。

**方法 A（推荐，一步安装）**：iPhone 用 Safari，地址栏粘贴打开：

```
apple-magnifier://install?url=https://gitee.com/limengweidawang/naizhongyi/releases/download/v2.0/NaizhongyiIOS.ipa
```

弹出 TrollStore 安装界面 → 点 **Install（安装）** → 完成 → 回桌面打开「奶中医」。

**方法 B**：Safari 打开 `https://gitee.com/limengweidawang/naizhongyi/releases/download/v2.0/NaizhongyiIOS.ipa` 下载 IPA → 在「文件」App 里点这个 IPA → 共享 → **TrollStore**（或长按 → 用 TrollStore 打开）→ Install。

> 如果 Gitee 链接打不开，临时替代：`https://github.com/lmw469/naizhongyi-ios/releases/download/ios-v2.0-build11/NaizhongyiIOS.ipa`（国内速度可能慢）。

## 第 4 步：以后更新（应用内一键，免重装、数据不丢）

1. 我这边发布新版：重新构建（build 号 +1）→ 新 IPA 上传到 Gitee Release（文件名保持 `NaizhongyiIOS.ipa`）→ 更新 Gitee 仓库根目录 `update.json` 里的 `iosVersionCode`、`iosVersionName`、`iosNotes`（换 tag 时同时改 `iosUrl`）。
2. 同学手机打开「奶中医」→ 右下角「我的」→ 页面最底下「检查更新」→ 点「检查更新」→ 显示“发现新版本 x.y，点下方「下载更新」”→ 点「下载更新」→ 自动跳进 TrollStore 安装界面 → 点 **Install（安装）** → 完成后打开就是新版。
   - 学习记录、错题本、笔记、云同步账号都会保留（同一 Bundle ID 覆盖安装）。
   - 如果点下载没有跳 TrollStore：回到第 2 步确认 URL Scheme Enabled 已开；或按方法 B 手动下载新 IPA 用 TrollStore 打开安装。

## 可以直接转发给同学的话

> 先确认你 iPhone 的 iOS 版本（设置→通用→关于本机→软件版本）：巨魔只支持 14.0–16.6.1、16.7 RC、17.0、26.6.1、27.0 RC–27.x，不在这个范围装不了，告诉我版本我再看别的办法。
> 装好 TrollStore 后：打开它 → 设置 → 打开 URL Scheme Enabled。
> 然后用 Safari 打开：`apple-magnifier://install?url=https://gitee.com/limengweidawang/naizhongyi/releases/download/v2.0/NaizhongyiIOS.ipa` → 点 Install 安装。
> 以后想更新：打开「奶中医」→ 我的 → 检查更新 → 下载更新 → 在 TrollStore 里点 Install 就行，进度不会丢。

## 发布者（你）的上传步骤

1. 把桌面 `NaizhongyiIOS.ipa` 上传到 Gitee 仓库 `limengweidawang/naizhongyi` 的 **v2.0 Release**（文件名保持 `NaizhongyiIOS.ipa`，别改名）。
2. 把桌面新的 `update.json` 覆盖到 Gitee 仓库根目录的 `update.json`（已合并安卓字段 + iOS 字段 `iosVersionCode/iosVersionName/iosUrl/iosNotes`；安卓端忽略 iOS 字段，不影响）。
3. 以后发新版：
   - 改 `project.yml` 的 `CFBundleVersion`（当前 11 → 12）和 `Store+Cloud` 外的 `APP_VERSION_CODE`（`Theme.swift` 里，当前 11 → 12）、`CFBundleShortVersionString` 视需要改版本名；
   - 云端重新构建 → 新 IPA 上传 Gitee（若是新 Release tag，`iosUrl` 跟着换）；
   - 更新 `update.json`：`iosVersionCode` 改成新 build 号、`iosVersionName`/`iosNotes` 写新版本说明、`iosUrl` 指向新 IPA。
   - 安卓字段保持原样即可。

## 常见问题

- **点链接没反应 / 没弹 TrollStore**：确认是用 Safari 打开、TrollStore 已装且 URL Scheme Enabled 已开。
- **TrollStore 里安装报错**：确认下载的 IPA 完整（1,713,670 字节），或换方法 B 手动安装。
- **同学系统已升级、不在支持范围**：巨魔无解，只能：① 借学校/朋友的开发者账号走 TestFlight；② 换我做的 PWA 网页版；③ 免费 Apple ID 自签（7 天重装）。
