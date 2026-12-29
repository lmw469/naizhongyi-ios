# 奶中医 iOS（v2.0 / build 11）移植进度

- 目标：iOS 16+ 原生 SwiftUI，完整对齐“奶中医11”（安卓 v11 / versionName 2.0）功能与鸿蒙 UI。
- 编译链路：GitHub Actions（macos-14 + XcodeGen，无签名 iphoneos Release 构建）→ 产物 `NaizhongyiIOS-unsigned.ipa` → Windows 上用 Sideloadly + 免费 Apple ID 装真机（7 天需重签）。
- 数据资产（复用安卓 assets，已复制到 `NaizhongyiIOS/Data/`）：cards.json(942 张)、cloze.json(62)、compare.json(38)、quiz.json(29 章/6467 题)、quick.json(21 章/208 组/839 段)。

## 进度清单

- [x] 工程骨架：`project.yml`（XcodeGen）、`Info.plist`（由 XcodeGen 生成）、App 图标、数据文件、`.github/workflows/ios.yml`
- [ ] 最小占位 App 跑通云端编译与 IPA 产物
- [ ] 模型 + 数据加载 + 持久化（UserDefaults/文件）
- [ ] 主题与公共控件（浅色星露谷 / 深色液态玻璃、底栏、弹层、输入框）
- [ ] 练习页：挖空填空、易混对比、对比小测、中药习题（答题卡/设置/笔记/纠错/统计）、模拟考试
- [ ] 复习页：闪卡、牌组筛选弹层、随机抽背
- [ ] 药典页：中药查询、快快记、TTS 控制条
- [ ] 我的页：主页、学习报告、卡库管理、批量导入、云端同步、护眼背景/显示/裁剪、提醒、头像、编辑卡片、大字模式
- [ ] 完整功能自测（通过云端构建日志修错 + 逐屏检查）
- [ ] 产出 unsigned IPA 并指导 Sideloadly 安装

## 移植来源

- 逻辑与数据格式：安卓 `C:\Users\Administrator\DevEcoStudioProjects\MyApplication-Android\app\src\main\java\com\study\tcm\`（MainActivity.kt + TcmUi*.kt）
- UI 规范：鸿蒙 `C:\Users\Administrator\DevEcoStudioProjects\MyApplication\entry\src\main\ets\pages\Index.ets`
