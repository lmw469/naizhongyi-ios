# 奶中医 iOS（versionName 2.0 / build 11）移植记录

- 目标：iOS 16+ 原生 SwiftUI（仅 iPhone 竖屏），完整对齐“奶中医11”（安卓 v11 / 鸿蒙最新版）功能。
- 构建链路：Codemagic 免费套餐（`mac_mini_m2`，500 分钟/月）→ `xcodegen generate` → `xcodebuild Release iphoneos CODE_SIGNING_ALLOWED=NO` → `NaizhongyiIOS-unsigned.ipa` → Windows 上用 Sideloadly + 免费 Apple ID 自签安装（7 天需重签）。
- 备用链路：`.github/workflows/ios.yml`（GitHub Actions macos-15-intel；当前账号 macOS runner 排不上队，未启用）。
- 数据资产：`NaizhongyiIOS/Data/`（复用安卓 assets；打包后在 .app 根目录）：cards.json(942 张)、cloze.json(62)、compare.json(38)、quiz.json(29 章/6467 题)、quick.json(21 章/208 组/839 段)。

## 代码结构

| 文件 | 内容 |
|---|---|
| `NaizhongyiIOS/NaizhongyiApp.swift` | @main 入口，注入 AppStore |
| `Models.swift` | Card/Cloze/Cmp/QuizQ/QuizCh/WrongStat/QuickChapter 等模型、今日日期工具 |
| `Theme.swift` | 星露谷色板、深色液态玻璃背景 GlassBackground、glassCard/glassPanel/modalGlass 修饰符、混色 |
| `AppStore.swift` | 全部 @Published 状态、资源加载与合并、持久化（UserDefaults + 文件）、颜色系统、SRS/记录/统计/实验计时/TTS/本地提醒 |
| `Store+Compare.swift` | 易混对比：分类（前 22 组经络含“经/脉”）、对比小测出题/作答/得分、错题易混匹配 |
| `Store+Summary.swift` | 本章提要解析 sLinesOf / sTableCell（对齐安卓/鸿蒙表格、药物条目、功用对比） |
| `Store+Quiz.swift` | 题库池（章节/题型/来源/只练未做/答完移除/全部错题）、答题/提交/解析生成（quizExplanation 全逻辑 + 快快记联动）、学习统计、笔记/纠错、模拟考试全部逻辑与计时 |
| `Store+Review.swift` | 到期卡片、随机抽背池/范围摘要、开始抽背、todayLearned |
| `Store+Herb.swift` | 中药查询/相似药/章节聚合、快快记掌握/随机抽一组/听未掌握/听本章、AVSpeechSynthesizer 朗读队列（HerbModel） |
| `Store+Mine.swift` | 报告统计函数、批量导入、头像照片处理、备份导出/导入、云同步（jsonstorage：注册/登录/上传/下载/头像）、更新检查 |
| `Components.swift` | TTextBtn/TDividerLine/TInputField(含密码)/TAreaField/ModalLayer/BottomSheet/HeaderTitle 等 |
| `LearnView.swift` | 练习页：挖空填空、易混对比、对比小测浮层、本章提要 |
| `QuizView.swift` | 中药习题主界面、作答反馈、笔记/纠错、练习设置弹层、答题卡浮层 |
| `ExamViews.swift` | 模拟考试：设置、进行中、结果、考试答题卡、交卷确认 |
| `ReviewView.swift` | 复习页：闪卡、评分按钮、随机抽背、牌组筛选弹层、抽背范围弹层 |
| `HerbView.swift` | 药典页：中药查询、朗读控制条、记忆组卡片、快快记（章节/搜索/随机/听） |
| `MineView.swift` | 我的页：主页、学习报告、卡库管理、云端同步、批量导入、时间滚轮、更新卡片 |
| `MineSheets.swift` | 相册选图（UIImagePickerController）、护眼背景弹层、护眼显示弹层、9:20 裁剪、头像弹窗、编辑卡片弹窗 |
| `RootView.swift` | 外壳（背景/内容/底栏/全部浮层）、底栏、全局浮层调度 |

## 进度

- [x] 工程骨架 + Codemagic 云构建跑通（无 Mac 出未签名 IPA）
- [x] 模型 + 数据加载 + 持久化
- [x] 主题与公共控件（浅色星露谷 / 深色液态玻璃）
- [x] 练习页：挖空、易混对比、对比小测、中药习题、答题卡、设置、笔记/纠错、统计、模拟考试
- [x] 复习页：闪卡、牌组筛选弹层、随机抽背
- [x] 药典页：中药查询、快快记、TTS 控制条
- [x] 我的页：主页、学习报告、卡库管理、批量导入、云同步、护眼背景/显示/裁剪、提醒、头像、编辑卡片、大字模式
- [x] 云端构建通过（Codemagic build #6，BUILD SUCCEEDED，IPA 1.70MB；含全部数据资产）
- [x] GitHub Release `ios-v2.1-build12` 发布 IPA 与 Xcode 工程
- [x] TrollStore（巨魔）适配：ad-hoc 签名 IPA、`apple-magnifier://install?url=` 应用内更新（`LSApplicationQueriesSchemes` 已加）、`update.json` 合并 iOS 字段、安装更新说明 `TROLLSTORE_GUIDE.md`
- [ ] 真机/模拟器运行实测（需要 macOS/iPhone；本机 Windows 无法运行 iOS 模拟器）

## 已知未验证 / 注意事项

1. 因本机无 macOS/iPhone，所有界面与交互只经过**编译验证**，未在 iOS 模拟器/真机逐屏点测；真机若出现闪退或布局问题，请把现象/截图发回，我按日志修。
2. `backdropBlur` 同样用渐变高光 + 近实玻璃近似；与鸿蒙观感略有差别。
3. 云同步与安卓/鸿蒙共用同一 jsonstorage 账号与 `nzy-sync-v4` 数据格式（算法逐行移植），但未在 iOS 真机实测。
4. 提醒使用本机通知（UNUserNotificationCenter），首次开启会弹系统通知权限；到点提醒在锁屏/通知中心显示。
5. 更新检查沿用 Gitee update.json 清单（iOS 读 iosVersionCode/iosVersionName/iosUrl/iosNotes 字段）；“下载更新”会通过 apple-magnifier:// 唤起 TrollStore 安装新 IPA，未装 TrollStore 时退回浏览器。
6. 护眼背景选图使用 UIImagePickerController（相册），仅静态图片；裁剪为 9:20 并输出 1080×2400 JPEG，保存到 App 沙盒。
