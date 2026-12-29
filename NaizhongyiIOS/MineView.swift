import SwiftUI

// MARK: - 我的页入口
struct MineView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        switch s.mineSub {
        case 1: MineManageView()
        case 2: MineCloudView()
        case 3: MineReportView()
        case 4: MineImportView()
        default: MineHomeView()
        }
    }
}

// MARK: - 通用行 / 胶囊 / 头部
struct MineRow<Right: View>: View {
    @EnvironmentObject var s: AppStore
    let title: String
    let subtitle: String
    @ViewBuilder let right: () -> Right
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(s.textC)
                    Text(subtitle).font(.system(size: 12)).foregroundColor(s.subC)
                        .fixedSize(horizontal: false, vertical: true)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                right()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

struct MinePill: View {
    let text: String
    let fg: Color
    let bg: Color
    var padH: CGFloat = 10
    var padV: CGFloat = 6
    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .bold))
            .foregroundColor(fg)
            .padding(.horizontal, padH)
            .padding(.vertical, padV)
            .background(bg)
            .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct MineGroupHeader: View {
    @EnvironmentObject var s: AppStore
    let title: String
    let dot: Color
    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 4).fill(dot).frame(width: 8, height: 8)
            Text(title).font(.system(size: 15, weight: .bold)).foregroundColor(s.textC)
            Spacer(minLength: 0)
        }
        .padding(.leading, 2)
    }
}

struct MineHeader: View {
    @EnvironmentObject var s: AppStore
    let title: String
    var topPad: Bool = true
    var right: AnyView? = nil
    var body: some View {
        HStack {
            TTextBtn(text: "← 返回", bg: s.cardC, fg: s.textC, radius: 8, fontSize: 14,
                     borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, padH: 11, padV: 6) {
                s.mineSub = 0
            }
            Spacer(minLength: 0)
            Text(title).font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
            Spacer(minLength: 0)
            if let r = right { r } else { Color.clear.frame(width: 56) }
        }
        .padding(.top, topPad ? 4 : 0)
    }
}

// MARK: - 我的主页
struct MineHomeView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Text("个人日志").font(.system(size: 24, weight: .bold)).foregroundColor(s.textC)
                    Spacer(minLength: 0)
                }

                // 头像卡
                HStack(spacing: 14) {
                    Button {
                        s.nickEdit = s.nickname
                        s.avatarTip = ""
                        s.showAvatar = true
                    } label: {
                        avatarView(size: 64, radius: 16, textSize: 28)
                    }
                    .buttonStyle(.plain)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(s.nickname).font(.system(size: 20, weight: .bold)).foregroundColor(s.textC)
                        Text("点击头像上传照片 / 印章 / 改昵称").font(.system(size: 12)).foregroundColor(s.subC)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard(s, radius: 16)

                // 三格统计卡
                HStack(spacing: 0) {
                    statCell(s.todayReviews, "今日复习", color: s.accentC)
                    Rectangle().fill(s.woodLightC).frame(width: 1, height: 40).opacity(0.6)
                    statCell(s.streakDays, "连续天数", color: s.accentC)
                    Rectangle().fill(s.woodLightC).frame(width: 1, height: 40).opacity(0.6)
                    statCell(s.totalReviews, "累计次数", color: s.darkMode ? s.textC : s.woodC)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 14)
                .glassCard(s, radius: 16)

                // 分组 1：学习与数据
                VStack(spacing: 8) {
                    MineGroupHeader(title: "学习与数据", dot: s.greenC)
                    VStack(spacing: 0) {
                        MineRow(title: "学习报告",
                                subtitle: "正确率 \(s.pctText())% · 薄弱章节 \(s.weakList().count) 个 · 今日已刷 \(s.reportToday()) 题",
                                right: { Text("›").font(.system(size: 24)).foregroundColor(s.subC) }) { s.mineSub = 3 }
                        TDividerLine()
                        MineRow(title: "卡库管理", subtitle: "搜索、编辑、删除（共 \(s.cards.count) 张）",
                                right: { Text("›").font(.system(size: 24)).foregroundColor(s.subC) }) { s.mineSub = 1 }
                        TDividerLine()
                        MineRow(title: "批量导入", subtitle: "支持“问题|答案|特殊刺法”快速导入",
                                right: { Text("›").font(.system(size: 24)).foregroundColor(s.subC) }) { s.mineSub = 4 }
                        TDividerLine()
                        MineRow(title: "云端同步",
                                subtitle: s.cloudLoggedIn ? ("账号：" + s.cloudAccount + " · 已登录，点上传/下载同步记录") : "登录账号后备份学习记录，删App重装也能找回",
                                right: { Text("›").font(.system(size: 24)).foregroundColor(s.subC) }) { s.mineSub = 2 }
                    }
                    .frame(maxWidth: .infinity)
                    .glassCard(s, radius: 16)
                }

                // 分组 2：外观与阅读
                VStack(spacing: 8) {
                    MineGroupHeader(title: "外观与阅读", dot: s.darkGreenC)
                    VStack(spacing: 0) {
                        MineRow(title: "护眼模式",
                                subtitle: s.darkMode ? "黑色液态玻璃 · 已开启" : "黑色液态玻璃，点击开启",
                                right: {
                                    MinePill(text: s.darkMode ? "已开" : "关闭",
                                             fg: s.darkMode ? .white : s.subC,
                                             bg: s.darkMode ? Color(hex: 0x3F6458) : SV_GREEN)
                                }) { s.darkMode.toggle(); s.saveSettings() }
                        TDividerLine()
                        MineRow(title: "大字模式",
                                subtitle: s.largeFont ? "题干、解析、口诀与闪卡正文已放大" : "放大刷题题干、解析、口诀与闪卡正文",
                                right: {
                                    MinePill(text: s.largeFont ? "已开" : "关闭",
                                             fg: s.largeFont ? .white : s.subC,
                                             bg: s.largeFont ? s.greenC : s.cardDarkC)
                                }) { s.largeFont.toggle(); s.saveV10Settings() }
                        TDividerLine()
                        MineRow(title: "护眼背景",
                                subtitle: s.eyeBgHasCustom ? "已使用本地图片 · 仅护眼模式显示" : (s.darkMode ? "默认黑色液态玻璃" : "默认黑色液态玻璃（仅护眼模式生效）"),
                                right: {
                                    MinePill(text: s.eyeBgHasCustom ? "更换" : "选择", fg: .white, bg: s.greenC)
                                }) { s.eyeBgTip = ""; s.showEyeBgSheet = true }
                        TDividerLine()
                        MineRow(title: "护眼显示", subtitle: "亮度 \(s.eyeBgBrightness)% · 模块 \(s.eyeGlassOpacity)%（仅护眼）",
                                right: { MinePill(text: "调节", fg: .white, bg: s.greenC) }) { s.showEyeDisplaySheet = true }
                    }
                    .frame(maxWidth: .infinity)
                    .glassCard(s, radius: 16)
                }

                // 分组 3：提醒
                VStack(spacing: 8) {
                    MineGroupHeader(title: "提醒", dot: s.darkGreenC)
                    VStack(spacing: 0) {
                        MineRow(title: "每日提醒",
                                subtitle: s.remindOn ? ("每天 " + String(format: "%02d:%02d", s.remindHour, s.remindMin) + " · 奶娃提醒你该复习了") : "开启后每天到点提醒你复习",
                                right: {
                                    MinePill(text: s.remindOn ? "已开" : "关闭",
                                             fg: s.remindOn ? .white : s.subC,
                                             bg: s.remindOn ? s.greenC : s.cardDarkC)
                                }) { s.remindOn.toggle(); s.applyDailyReminder() }
                        TDividerLine()
                        MineRow(title: "提醒时间", subtitle: "当前 " + String(format: "%02d:%02d", s.remindHour, s.remindMin) + "，点击展开调整",
                                right: {
                                    MinePill(text: s.remindTimeOpen ? "收起" : "展开", fg: .white,
                                             bg: s.darkMode ? Color(hex: 0x3F6458) : SV_WOOD)
                                }) { s.remindTimeOpen.toggle() }
                        if s.remindTimeOpen {
                            VStack(spacing: 12) {
                                HStack(spacing: 0) {
                                    TimeWheel(values: Array(0...23), selected: s.remindHour, dark: s.darkMode) { s.remindHour = $0 }
                                        .frame(width: 90)
                                    Text(":").font(.system(size: 34, weight: .bold)).foregroundColor(s.textC)
                                    TimeWheel(values: Array(0...59), selected: s.remindMin, dark: s.darkMode) { s.remindMin = $0 }
                                        .frame(width: 90)
                                }
                                .frame(maxWidth: .infinity)
                                TTextBtn(text: "确定", bg: s.greenC, fg: .white, radius: 12, fontSize: 14, padV: 12, fillWidth: true) {
                                    s.saveV10Settings()
                                    if s.remindOn { s.applyDailyReminder() }
                                    s.remindTimeOpen = false
                                }
                            }
                            .padding(12)
                            .background(s.cardDarkC)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .padding(.horizontal, 12)
                            .padding(.bottom, 12)
                        }
                        if !s.remindTip.isEmpty {
                            Text(s.remindTip)
                                .font(.system(size: 12))
                                .foregroundColor(s.subC)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.horizontal, 16)
                                .padding(.bottom, 12)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .glassCard(s, radius: 16)
                }

                UpdateCardView()
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 20)
        }
    }

    private func statCell(_ v: Int, _ label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(v)").font(.system(size: 24, weight: .bold)).foregroundColor(color)
            Text(label).font(.system(size: 11)).foregroundColor(s.subC)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    func avatarView(size: CGFloat, radius: CGFloat, textSize: CGFloat) -> some View {
        if let img = s.avatarImage {
            Image(uiImage: img)
                .resizable()
                .scaledToFill()
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: radius))
                .overlay(RoundedRectangle(cornerRadius: radius).stroke(s.woodC, lineWidth: s.darkMode ? 1 : 2))
        } else {
            ZStack {
                RoundedRectangle(cornerRadius: radius).fill(Color(argb: s.avatarBgVal))
                Text(s.avatarText).font(.system(size: textSize, weight: .bold)).foregroundColor(.white)
            }
            .frame(width: size, height: size)
            .overlay(RoundedRectangle(cornerRadius: radius).stroke(s.woodC, lineWidth: s.darkMode ? 1 : 2))
        }
    }
}

extension Color {
    init(argb: Int64) {
        let v = UInt32(truncatingIfNeeded: argb)
        self.init(hex: v & 0xFFFFFF, alpha: Double((v >> 24) & 0xFF) / 255.0)
    }
}

// MARK: - 时间滚轮（自绘，对应 TWheel）
struct TimeWheel: View {
    let values: [Int]
    let selected: Int
    let dark: Bool
    let onChange: (Int) -> Void

    @State private var accum: CGFloat = 0

    var body: some View {
        let idx = values.firstIndex(of: selected) ?? 0
        let step: CGFloat = 36
        VStack(spacing: 0) {
            ForEach([-2, -1, 0, 1, 2], id: \.self) { off in
                let pos = idx + off
                let txt = (pos >= 0 && pos < values.count) ? String(format: "%02d", values[pos]) : ""
                let size: CGFloat = off == 0 ? 20 : (abs(off) == 1 ? 16 : 14)
                let col: Color = off == 0 ? (dark ? .white : Color(hex: 0x111827)) : (abs(off) == 1 ? (dark ? Color(hex: 0xB8B8BA) : Color(hex: 0x6B7280)) : (dark ? Color(hex: 0xF4F6F5, alpha: 0.48) : Color(hex: 0x9CA3AF)))
                Text(txt)
                    .font(.system(size: size, weight: off == 0 ? .bold : .regular))
                    .foregroundColor(col)
                    .frame(maxWidth: .infinity)
                    .frame(height: step)
            }
        }
        .frame(height: 180)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 4)
                .onChanged { v in
                    let dy = v.translation.height
                    let delta = dy - accum
                    if delta <= -step {
                        if idx + 1 < values.count { onChange(values[idx + 1]) }
                        accum = dy
                    } else if delta >= step {
                        if idx - 1 >= 0 { onChange(values[idx - 1]) }
                        accum = dy
                    }
                }
                .onEnded { _ in accum = 0 }
        )
    }
}

// MARK: - 应用内更新卡片
struct UpdateCardView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("检查更新").font(.system(size: 16, weight: .bold)).foregroundColor(s.textC)
                    Text(s.updHasNew ? ("发现新版本 " + s.updVersionName) : "Gitee 发布后在这里一键更新")
                        .font(.system(size: 12))
                        .foregroundColor(s.subC)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if s.updHasNew && !s.updDownloading {
                    TTextBtn(text: "下载更新", bg: s.greenC, fg: .white, radius: 8, fontSize: 12, padH: 10, padV: 6) {
                        s.downloadUpdate()
                    }
                } else {
                    TTextBtn(text: s.updDownloading ? ("下载中 \(s.updProgress)%") : (s.updChecking ? "检查中…" : "检查更新"),
                             bg: s.greenC, fg: .white, radius: 8, fontSize: 12, padH: 10, padV: 6, enabled: !s.updChecking) {
                        Task { await s.checkUpdate(manual: true) }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 13)

            if !s.updTip.isEmpty || (s.updHasNew && !s.updNotes.isEmpty) {
                Rectangle().fill(s.woodLightC.opacity(0.5)).frame(height: 1).padding(.horizontal, 16)
                VStack(alignment: .leading, spacing: 4) {
                    if !s.updTip.isEmpty {
                        Text(s.updTip).font(.system(size: 12)).foregroundColor(s.subC).lineSpacing(3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if s.updHasNew && !s.updNotes.isEmpty {
                        Text(s.updNotes).font(.system(size: 12)).foregroundColor(s.textC).lineSpacing(3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 12)
            }
        }
        .frame(maxWidth: .infinity)
        .glassCard(s, radius: 16)
    }
}

// MARK: - 学习报告
struct MineReportView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        let att = s.wrongObj.values.reduce(0) { $0 + $1.attempts }
        let cor = s.wrongObj.values.reduce(0) { $0 + $1.correct }
        let acc = att > 0 ? cor * 100 / att : 0
        let weak = s.weakList()
        let today = s.reportToday()
        let due = s.dueCountAll()
        ScrollView {
            VStack(spacing: 16) {
                MineHeader(title: "学习报告", right: AnyView(
                    TTextBtn(text: "刷新", bg: s.cardC, fg: s.textC, radius: 8, fontSize: 14,
                             borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, padH: 11, padV: 6) {}
                ))

                if !s.examDateSaved.isEmpty {
                    VStack(spacing: 6) {
                        Text(s.examCountdown()).font(.system(size: 24, weight: .bold)).foregroundColor(.white)
                        Text("目标考试日期：" + s.examDateSaved)
                            .font(.system(size: 13))
                            .foregroundColor(s.darkMode ? Color(hex: 0xB6CCC2) : Color(hex: 0xE4F2DC))
                    }
                    .padding(18)
                    .frame(maxWidth: .infinity)
                    .background(s.dangerC)
                    .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color(hex: 0x8F3A28), lineWidth: 2))
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                // 学习总览
                VStack(alignment: .leading, spacing: 10) {
                    Text("学习总览").font(.system(size: 17, weight: .bold)).foregroundColor(s.textC)
                    Text("累计做题 \(att) 题 · 正确 \(cor) 题 · 正确率 \(acc)%").font(.system(size: 14)).foregroundColor(s.textC)
                    Text("今日刷题 \(today) 题 · 连续学习 \(s.streakDays) 天").font(.system(size: 14)).foregroundColor(s.textC)
                    Text("待练错题 \(s.totalWrong()) 题 · 今日待复习闪卡 \(due) 张").font(.system(size: 14)).foregroundColor(s.textC)
                    Text("快快记已掌握 \(s.quickMastered.count) / 208 组").font(.system(size: 14)).foregroundColor(s.textC)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard(s, radius: 16)

                // 目标考试日期
                VStack(alignment: .leading, spacing: 10) {
                    Text("目标考试日期（YYYY-MM-DD）").font(.system(size: 17, weight: .bold)).foregroundColor(s.textC)
                    HStack(spacing: 8) {
                        TInputField(placeholder: "如 2027-06-15",
                                    text: Binding(get: { s.examDateInput }, set: { s.examDateInput = $0 }),
                                    height: 44, fontSize: 15)
                        TTextBtn(text: "保存", bg: s.greenC, fg: .white, radius: 10, fontSize: 14, padH: 14, padV: 10) {
                            let v = s.examDateInput.trimmingCharacters(in: .whitespacesAndNewlines)
                            let ok = v.range(of: "^\\d{4}-\\d{2}-\\d{2}$", options: .regularExpression) != nil && daysToDate(v) != nil
                            if !ok {
                                s.examDateTip = "日期格式不正确，请输入 YYYY-MM-DD（如 2027-06-15）"
                            } else {
                                s.examDateSaved = v
                                s.examDateTip = "已保存目标考试日期：" + v + "（" + s.examCountdown() + "）"
                                s.saveV10Settings()
                            }
                        }
                    }
                    HStack(spacing: 8) {
                        TTextBtn(text: "清除日期", bg: s.cardC, fg: s.wrongTextC, radius: 10, fontSize: 13,
                                 borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 12, padV: 7) {
                            s.examDateSaved = ""
                            s.examDateInput = ""
                            s.examDateTip = "已清除目标考试日期"
                            s.saveV10Settings()
                        }
                        if !s.examDateSaved.isEmpty {
                            Text(s.examCountdown()).font(.system(size: 13, weight: .bold)).foregroundColor(s.textC)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    if !s.examDateTip.isEmpty {
                        Text(s.examDateTip).font(.system(size: 12)).foregroundColor(s.subC)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard(s, radius: 16)

                // 今日任务
                VStack(alignment: .leading, spacing: 10) {
                    Text("今日任务").font(.system(size: 17, weight: .bold)).foregroundColor(s.textC)
                    Text("今日刷题进度：\(today) / \(s.dailyGoal) 题").font(.system(size: 14)).foregroundColor(s.textC)
                    HStack(spacing: 6) {
                        ForEach([10, 20, 30], id: \.self) { g in
                            let sel = s.dailyGoal == g
                            TTextBtn(text: "\(g) 题/天", bg: sel ? s.greenC : s.cardC, fg: sel ? .white : s.textC,
                                     radius: 12, fontSize: 13, weight: sel ? .bold : .medium,
                                     borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 12, padV: 6) {
                                s.dailyGoal = g
                                s.saveV10Settings()
                            }
                        }
                    }
                    Text("每日刷题目标当前为 \(s.dailyGoal) 题，可切换 10 / 20 / 30。").font(.system(size: 12)).foregroundColor(s.subC)
                    HStack(spacing: 8) {
                        TTextBtn(text: "去刷题", bg: s.greenC, fg: .white, radius: 10, fontSize: 13, padH: 12, padV: 8) {
                            s.tab = 0; s.mineSub = 0; s.learnMode = 2; s.examMode = 0
                            s.wrongAll = false; s.wrongOnly = false; s.favOnly = false; s.quizHideDone = false; s.quizTypeFilter = "全部"
                            s.qIdx = 0; s.picked = []; s.submitted = false
                        }
                        TTextBtn(text: "去练错题（\(s.totalWrong())）", bg: s.dangerC, fg: .white, radius: 10, fontSize: 13, padH: 12, padV: 8) {
                            s.tab = 0; s.mineSub = 0; s.learnMode = 2; s.examMode = 0
                            s.wrongAll = false; s.wrongAllPos = 0; s.wrongOnly = true; s.favOnly = false; s.quizHideDone = false; s.quizTypeFilter = "全部"
                            s.qIdx = 0; s.picked = []; s.submitted = false
                        }
                    }
                    HStack(spacing: 8) {
                        TTextBtn(text: "复习闪卡（\(due)）", bg: s.woodC, fg: .white, radius: 10, fontSize: 13, padH: 12, padV: 8) {
                            s.tab = 1; s.mineSub = 0; s.reviewMode = 0; s.duePos = 0; s.flipped = false
                        }
                        TTextBtn(text: "抽一组快快记", bg: s.darkGreenC, fg: .white, radius: 10, fontSize: 13, padH: 12, padV: 8) {
                            s.tab = 2; s.mineSub = 0; s.herbViewMode = "quick"; s.quickKw = ""
                            s.startQuickPractice()
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard(s, radius: 16)

                // 近 7 天学习趋势
                VStack(alignment: .leading, spacing: 8) {
                    Text("近 7 天学习趋势（次）").font(.system(size: 17, weight: .bold)).foregroundColor(s.textC)
                    let cal = Calendar.current
                    let todayDate = cal.startOfDay(for: Date())
                    let days: [Date] = (0...6).reversed().compactMap { cal.date(byAdding: .day, value: -$0, to: todayDate) }
                    let counts: [Int] = days.map { s.studyDaily[dateKey($0)] ?? 0 }
                    let maxc = max(1, counts.max() ?? 0)
                    ForEach(Array(days.enumerated()), id: \.offset) { (i, d) in
                        HStack(spacing: 8) {
                            Text(monthDay(d)).font(.system(size: 11)).foregroundColor(s.subC).frame(width: 44, alignment: .leading)
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4).fill(s.cardDarkC)
                                    if counts[i] > 0 {
                                        RoundedRectangle(cornerRadius: 4).fill(s.greenC)
                                            .frame(width: geo.size.width * CGFloat(counts[i]) / CGFloat(maxc))
                                    }
                                }
                            }
                            .frame(height: 16)
                            Text("\(counts[i])").font(.system(size: 12, weight: .bold)).foregroundColor(s.textC).frame(width: 40, alignment: .trailing)
                        }
                    }
                    Text("从本版本开始记录每日学习趋势，无历史记录时显示 0。").font(.system(size: 12)).foregroundColor(s.subC)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard(s, radius: 16)

                // 薄弱章节诊断
                VStack(alignment: .leading, spacing: 10) {
                    Text("薄弱章节诊断（前三名）").font(.system(size: 17, weight: .bold)).foregroundColor(s.textC)
                    if weak.isEmpty {
                        Text("数据不足：暂无做题量达到 10 次以上的章节，完成更多题目后再生成薄弱诊断。")
                            .font(.system(size: 13)).foregroundColor(s.subC).lineSpacing(3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    ForEach(Array(weak.prefix(3).enumerated()), id: \.offset) { (idx, ci) in
                        VStack(alignment: .leading, spacing: 6) {
                            Text("第 \(idx + 1) 名 · " + s.chapters[ci].title).font(.system(size: 15, weight: .bold)).foregroundColor(s.textC)
                            Text("已做 \(s.chDone(ci)) / \(s.chapters[ci].questions.count) 题 · 正确率 \(s.chapAcc(ci))% · 待练错题 \(s.chWrong(ci)) 题")
                                .font(.system(size: 13)).foregroundColor(s.textC)
                            TTextBtn(text: "专项练习", bg: s.dangerC, fg: .white, radius: 10, fontSize: 13, padH: 14, padV: 8) {
                                s.tab = 0; s.learnMode = 2; s.examMode = 0; s.mineSub = 0; s.qCh = ci; s.qIdx = 0
                                s.picked = []; s.submitted = false
                                s.wrongAll = false; s.wrongOnly = false; s.favOnly = false; s.quizHideDone = false; s.quizTypeFilter = "全部"
                                s.saveProgress()
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassPanel(s, radius: 14, lightBorderW: 2, lightBorder: s.woodLightC)
                    }
                    Text("薄弱章节数（正确率低于 70% 且有足够样本）：\(weak.count) 个").font(.system(size: 12)).foregroundColor(s.subC)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard(s, radius: 16)

                // 全部章节掌握
                VStack(alignment: .leading, spacing: 8) {
                    Text("全部章节掌握").font(.system(size: 17, weight: .bold)).foregroundColor(s.textC)
                    ForEach(Array(s.chapters.enumerated()), id: \.offset) { (ci, ch) in
                        let a = s.chapAttempts(ci)
                        HStack(spacing: 8) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ch.title + (a < 10 ? "（数据不足）" : "")).font(.system(size: 13, weight: .bold)).foregroundColor(s.textC)
                                Text("已做 \(s.chDone(ci))/\(ch.questions.count) · 正确率 " + (a > 0 ? "\(s.chapAcc(ci))%" : "暂无") + " · 待练错题 \(s.chWrong(ci))")
                                    .font(.system(size: 11)).foregroundColor(s.subC)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            TTextBtn(text: "专项练习", bg: s.greenC, fg: .white, radius: 8, fontSize: 12, padH: 10, padV: 6) {
                                s.tab = 0; s.learnMode = 2; s.examMode = 0; s.mineSub = 0; s.qCh = ci; s.qIdx = 0
                                s.picked = []; s.submitted = false
                                s.wrongAll = false; s.wrongOnly = false; s.favOnly = false; s.quizHideDone = false; s.quizTypeFilter = "全部"
                                s.saveProgress()
                            }
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(s.cardC)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .glassCard(s, radius: 16)
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)
            .padding(.bottom, 20)
        }
    }
}

// MARK: - 卡库管理
struct MineManageView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        let filtered = Array(s.cards.filter { c in
            (s.manDeck == "全部" || c.deck == s.manDeck) && (s.manKw.isEmpty || c.tag.contains(s.manKw) || c.question.contains(s.manKw) || c.answer.contains(s.manKw) || c.deck.contains(s.manKw))
        }.prefix(120))
        VStack(spacing: 12) {
            MineHeader(title: "卡库管理（\(s.cards.count)张）")
            TInputField(placeholder: "搜索穴位名、定位、主治或经脉...",
                        text: Binding(get: { s.manKw }, set: { s.manKw = $0 }), height: 42, fontSize: 14)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    let decks = ["全部"] + distinctDecks()
                    ForEach(decks, id: \.self) { d in
                        let sel = s.manDeck == d
                        TTextBtn(text: d, bg: sel ? s.greenC : s.cardC, fg: sel ? .white : s.textC, radius: 14, fontSize: 12,
                                 weight: .medium, borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 12, padV: 6) {
                            s.manDeck = d
                        }
                    }
                }
            }
            if !filtered.isEmpty {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(filtered) { c in
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    HStack(spacing: 6) {
                                        if c.isKey {
                                            Text("重点")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundColor(.white)
                                                .padding(.horizontal, 6)
                                                .padding(.vertical, 2)
                                                .background(s.darkMode ? Color(hex: 0x26423A) : SV_GOLD)
                                                .clipShape(RoundedRectangle(cornerRadius: 6))
                                        }
                                        Text(c.deck + " · " + c.tag).font(.system(size: 11, weight: .bold)).foregroundColor(s.subC)
                                    }
                                    Spacer(minLength: 0)
                                    Text("Lv.\(c.level)").font(.system(size: 11)).foregroundColor(s.subC)
                                }
                                Text(c.question).font(.system(size: 15, weight: .bold)).foregroundColor(s.textC)
                                    .lineLimit(2).frame(maxWidth: .infinity, alignment: .leading)
                                Text(c.answer).font(.system(size: 13)).foregroundColor(s.subC).lineSpacing(3)
                                    .lineLimit(2).frame(maxWidth: .infinity, alignment: .leading)
                                HStack(spacing: 10) {
                                    TTextBtn(text: "编辑", bg: s.cardDarkC, fg: s.textC, radius: 8, fontSize: 13,
                                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, height: 34, fillWidth: true) {
                                        s.editId = c.id
                                        s.editTag = c.tag
                                        s.editDeck = c.deck
                                        s.editQ = c.question
                                        s.editA = c.answer
                                        s.editN = c.needling
                                        s.editKey = c.isKey
                                    }
                                    TTextBtn(text: "删除", bg: s.cardDarkC, fg: s.subC, radius: 8, fontSize: 13,
                                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, height: 34, fillWidth: true) {
                                        s.cards = s.cards.filter { $0.id != c.id }
                                        if !s.deletedIds.contains(c.id) { s.deletedIds.append(c.id) }
                                        s.persistCards()
                                    }
                                }
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .glassCard(s, radius: 14)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 6) {
                    Text("没有找到匹配的卡片").font(.system(size: 15, weight: .bold)).foregroundColor(s.woodC)
                    Text("试试更换关键词或经脉筛选").font(.system(size: 12)).foregroundColor(s.subC)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func distinctDecks() -> [String] {
        var seen: [String] = []
        for c in s.cards where !seen.contains(c.deck) { seen.append(c.deck) }
        return seen
    }
}

// MARK: - 云端同步
struct MineCloudView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        VStack(spacing: 12) {
            MineHeader(title: "云端同步")
            Text("登录你的账号后，学习记录会存到你专属的云记录里。以后就算删掉App重新安装，只要登录同一账号点「从云端下载」就能找回来。同学之间各用各的账号，互不干扰。")
                .font(.system(size: 12))
                .foregroundColor(s.subC)
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(s.cardDarkC)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            if s.cloudLoggedIn {
                Text("当前账号：" + s.cloudAccount).font(.system(size: 15, weight: .bold)).foregroundColor(s.textC)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 10) {
                    TTextBtn(text: "上传到云端", bg: s.greenC, fg: .white, radius: 12, fontSize: 15, borderW: 2,
                             borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 46, fillWidth: true) {
                        Task { await s.cloudUpload() }
                    }
                    TTextBtn(text: "从云端下载", bg: s.cardC, fg: s.textC, radius: 12, fontSize: 15,
                             borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 46, fillWidth: true) {
                        Task { await s.cloudDownload() }
                    }
                }
                if !s.cloudTip.isEmpty {
                    Text(s.cloudTip).font(.system(size: 13)).foregroundColor(s.accentC).lineSpacing(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if !s.avatarTip.isEmpty {
                    Text(s.avatarTip).font(.system(size: 12)).foregroundColor(s.woodC).lineSpacing(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                TTextBtn(text: "退出登录", bg: s.cardC, fg: s.wrongTextC, radius: 12, fontSize: 14,
                         borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 42, fillWidth: true) {
                    s.cloudLogout()
                }
            } else {
                Text("账号（如学号、手机号或英文名）").font(.system(size: 13, weight: .bold)).foregroundColor(s.woodC)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TInputField(placeholder: "例如：填写你的学号或手机号",
                            text: Binding(get: { s.cloudAccount }, set: { s.cloudAccount = $0 }), height: 46, fontSize: 15)
                Text("密码（至少6位，自己记好）").font(.system(size: 13, weight: .bold)).foregroundColor(s.woodC)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TInputField(placeholder: "请输入密码",
                            text: Binding(get: { s.cloudPwd }, set: { s.cloudPwd = $0 }), height: 46, fontSize: 15, secure: true)
                HStack(spacing: 10) {
                    TTextBtn(text: "登录", bg: s.greenC, fg: .white, radius: 12, fontSize: 15, borderW: 2,
                             borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 46, fillWidth: true) {
                        Task { await s.cloudLogin() }
                    }
                    TTextBtn(text: "注册新账号", bg: s.cardC, fg: s.textC, radius: 12, fontSize: 15,
                             borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 46, fillWidth: true) {
                        Task { await s.cloudRegister() }
                    }
                }
                Text("新同学：填好账号密码点「注册新账号」即可（会同时把当前学习记录上传）。已注册过的：点「登录」，登录成功后再点「从云端下载」恢复。")
                    .font(.system(size: 12))
                    .foregroundColor(s.subC)
                    .lineSpacing(4)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !s.cloudLoginTip.isEmpty {
                Text(s.cloudLoginTip).font(.system(size: 13, weight: .bold)).foregroundColor(s.accentC).lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

// MARK: - 批量导入
struct MineImportView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        VStack(spacing: 12) {
            MineHeader(title: "批量导入", topPad: false)
            Text("格式：问题|答案|刺法(选填)，每行一条")
                .font(.system(size: 12))
                .foregroundColor(s.woodC)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(s.cardDarkC)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            HStack(spacing: 10) {
                TInputField(placeholder: "经脉", text: Binding(get: { s.importDeck }, set: { s.importDeck = $0 }),
                            height: 40, fontSize: 14, radius: 10, borderW: s.darkMode ? 1 : 1.5)
                TInputField(placeholder: "标签", text: Binding(get: { s.importTag }, set: { s.importTag = $0 }),
                            height: 40, fontSize: 14, radius: 10, borderW: s.darkMode ? 1 : 1.5)
            }
            HStack {
                Text("标记为重点穴位").font(.system(size: 13)).foregroundColor(s.textC)
                Spacer(minLength: 0)
                TTextBtn(text: s.importAsKey ? "重点" : "普通",
                         bg: s.importAsKey ? s.darkGreenC : s.cardDarkC,
                         fg: s.importAsKey ? .white : s.textC, radius: 8, fontSize: 12, padH: 12, padV: 4) {
                    s.importAsKey.toggle()
                }
            }
            TAreaField(placeholder: "在此粘贴多行文本...", text: Binding(get: { s.importText }, set: { s.importText = $0 }),
                       height: 280, fontSize: 15, radius: 12, bg: s.cardC)
            if !s.importTip.isEmpty {
                Text(s.importTip).font(.system(size: 13, weight: .bold)).foregroundColor(s.accentC)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            TTextBtn(text: "一键导入到卡库", bg: s.greenC, fg: .white, radius: 12, fontSize: 15, borderW: 2,
                     borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 46, fillWidth: true) {
                s.handleBatchImport()
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
