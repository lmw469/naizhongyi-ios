import SwiftUI

// MARK: - 药典页（HerbView）
struct HerbView: View {
    @EnvironmentObject var s: AppStore
    @StateObject private var ui = HerbModel()

    var body: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("药典").font(.system(size: 24, weight: .bold)).foregroundColor(s.textC)
                Text("中药学 · 查询与快快记").font(.system(size: 12)).foregroundColor(s.subC)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 0) {
                ForEach(0..<2, id: \.self) { i in
                    let mode = i == 0 ? "herb" : "quick"
                    let sel = s.herbViewMode == mode
                    Button {
                        ui.stop()
                        s.herbViewMode = mode
                        s.saveV10Settings()
                    } label: {
                        Text(i == 0 ? "中药查询" : "快快记")
                            .font(.system(size: 14, weight: sel ? .bold : .medium))
                            .foregroundColor(sel ? .white : s.textC)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(sel ? s.greenC : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 9))
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(4)
            .glassPanel(s, radius: 12, lightBorderW: 2, lightBorder: s.woodLightC)

            if s.herbViewMode == "quick" {
                QuickMemoryView(ui: ui)
            } else {
                HerbLookupView(ui: ui)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .onDisappear { ui.stop() }
    }
}

// MARK: - 中药查询
struct HerbLookupView: View {
    @EnvironmentObject var s: AppStore
    @ObservedObject var ui: HerbModel

    var body: some View {
        VStack(spacing: 12) {
            TInputField(placeholder: "搜索药名/功效/症状，如：脾虚泄泻、黄芪、清热…",
                        text: Binding(get: { s.herbKw }, set: { s.herbKw = $0; ui.searchPick = ""; ui.quickPick = "" }),
                        height: 44, fontSize: 14)
            let kw = s.herbKw.trimmingCharacters(in: .whitespacesAndNewlines)
            if !kw.isEmpty {
                searchResults
            } else {
                chapterList
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var searchResults: some View {
        let res = s.herbSearchResults()
        return Group {
            Text("检索结果（\(res.count)）· 在下面区域内上下滑看全部")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(s.woodC)
                .frame(maxWidth: .infinity, alignment: .leading)
            ScrollView {
                VStack(alignment: .leading, spacing: 8) {
                    if res.isEmpty {
                        Text("没有找到匹配的药，试试换个关键词（如功效：清热、利水、止咳）")
                            .font(.system(size: 13))
                            .foregroundColor(s.subC)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(s.cardC)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodLightC, lineWidth: 1))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    ForEach(res) { c in
                        resultCard(c)
                    }
                    Spacer().frame(height: 10)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func resultCard(_ c: Card) -> some View {
        let tips = s.quickTipsFor(c.tag)
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text(c.tag)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(s.greenC)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                Text(c.deck + (c.isKey ? " · 重点" : ""))
                    .font(.system(size: 11))
                    .foregroundColor(s.subC)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Text(c.question)
                .font(.system(size: s.fs(13), weight: .bold))
                .foregroundColor(s.textC)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(c.answer)
                .font(.system(size: s.fs(12)))
                .foregroundColor(s.subC)
                .lineSpacing(max(0, s.fs(18) - s.fs(12) * 1.2))
                .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
                TTextBtn(text: "看相似药", bg: .clear, fg: s.woodC, radius: 10, fontSize: 12, borderW: 1,
                         borderColor: s.woodLightC, padH: 10, padV: 5) {
                    ui.searchPick = (ui.searchPick == c.id) ? "" : c.id
                }
                TTextBtn(text: "去复习这张卡 ›", bg: .clear, fg: s.accentC, radius: 10, fontSize: 12, padH: 10, padV: 5) {
                    s.dueDeck = c.deck
                    s.tab = 1
                    s.mineSub = 0
                    s.duePos = 0
                    s.flipped = false
                }
                if !tips.isEmpty {
                    TTextBtn(text: ui.quickPick == c.id ? "收起口诀" : "看口诀", bg: .clear, fg: s.woodC, radius: 10, fontSize: 12,
                             borderW: 1, borderColor: s.woodLightC, padH: 10, padV: 5) {
                        ui.quickPick = (ui.quickPick == c.id) ? "" : c.id
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text("点我朗读这味药")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(s.woodC)
                .onTapGesture {
                    ui.searchPick = c.id
                    s.speak(c.tag + "。" + c.answer)
                }
            if ui.searchPick == c.id {
                Text("同类功效推荐：" + s.similarHerbs(c).map { $0.tag }.joined(separator: "、"))
                    .font(.system(size: 12))
                    .foregroundColor(s.woodC)
                    .lineSpacing(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if ui.quickPick == c.id {
                VStack(alignment: .leading, spacing: 5) {
                    Text("快快记 · 口诀 / 联想").font(.system(size: 12, weight: .bold)).foregroundColor(s.woodC)
                    ForEach(tips, id: \.self) { t in
                        Text(t)
                            .font(.system(size: s.fs(13)))
                            .foregroundColor(s.woodC)
                            .lineSpacing(max(0, s.fs(21) - s.fs(13) * 1.2))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(s.cardDarkC)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(s.woodLightC, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(s.cardC)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.darkMode ? s.woodLightC : s.woodC, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var chapterList: some View {
        let decks = s.herbDeckList
        let hc = s.herbCards
        return Group {
            Text("教材章节")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(s.woodC)
                .frame(maxWidth: .infinity, alignment: .leading)
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(spacing: 0) {
                        ForEach(Array(decks.enumerated()), id: \.offset) { (di, deck) in
                            Button {
                                s.dueDeck = deck
                                s.tab = 1
                                s.mineSub = 0
                                s.duePos = 0
                                s.flipped = false
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(deck).font(.system(size: 15, weight: .bold)).foregroundColor(s.textC)
                                        Text("\(hc.filter { $0.deck == deck }.count) 张卡片")
                                            .font(.system(size: 12))
                                            .foregroundColor(s.subC)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    Text("去复习 ›").font(.system(size: 13, weight: .bold)).foregroundColor(s.accentC)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            if di != decks.count - 1 {
                                HStack { Spacer(minLength: 0); Rectangle().fill(s.dividerC).frame(height: 1).frame(maxWidth: .infinity); Spacer(minLength: 0) }
                                    .padding(.horizontal, 14)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .glassCard(s, radius: 14)

                    Text("新世纪第5版 · 总论与各论常用药已内置，复习页可按「中药总论 / 解表药」等分类筛选，挖空与易混对比页也包含中药题。")
                        .font(.system(size: 11))
                        .foregroundColor(s.subC)
                        .lineSpacing(3)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Spacer().frame(height: 10)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

// MARK: - 朗读控制条
struct TtsBarView: View {
    @EnvironmentObject var s: AppStore
    @ObservedObject var ui: HerbModel

    var body: some View {
        if ui.playing && !ui.queue.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Text("正在播放 第 \(ui.qIdx + 1) / \(ui.queue.count) 组" + (ui.label.isEmpty ? "" : " · " + ui.label))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(s.textC)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 8) {
                    TTextBtn(text: "⏮ 上一组", bg: s.cardDarkC, fg: s.textC, radius: 8, fontSize: 12,
                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 10, padV: 7) {
                        ui.prev()
                    }
                    TTextBtn(text: "⏹ 停止", bg: s.dangerC, fg: .white, radius: 8, fontSize: 12, padH: 10, padV: 7) {
                        ui.stop()
                    }
                    TTextBtn(text: "⏭ 下一组", bg: s.cardDarkC, fg: s.textC, radius: 8, fontSize: 12,
                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 10, padV: 7) {
                        ui.next()
                    }
                    TTextBtn(text: "语速：" + ui.speedLabel(), bg: s.cardDarkC, fg: s.textC, radius: 8, fontSize: 12,
                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 10, padV: 7) {
                        ui.cycleSpeed()
                    }
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(s.cardC)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.greenC, lineWidth: 2))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        if !ui.doneTip.isEmpty {
            Text(ui.doneTip)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(s.woodC)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(s.cardDarkC)
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .onTapGesture { ui.doneTip = "" }
        }
    }
}

// MARK: - 记忆组卡片
struct QuickGroupCardView: View {
    @EnvironmentObject var s: AppStore
    @ObservedObject var ui: HerbModel
    let g: QuickGroup
    let chapterTitle: String
    let ci: Int
    let gi: Int
    let showChapter: Bool
    let hideTips: Bool

    var body: some View {
        let mastered = s.isQuickMastered(ci, gi)
        VStack(alignment: .leading, spacing: 8) {
            if showChapter {
                Text(chapterTitle).font(.system(size: 12, weight: .bold)).foregroundColor(s.woodC)
            }
            HStack(spacing: 8) {
                Text(g.label)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(s.goldC)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                if !g.section.isEmpty {
                    Text(g.section)
                        .font(.system(size: 12))
                        .foregroundColor(s.subC)
                        .lineSpacing(3)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            HStack(spacing: 8) {
                TTextBtn(text: "🔊 朗读", bg: .clear, fg: s.woodC, radius: 8, fontSize: 11, borderW: 1,
                         borderColor: s.woodLightC, padH: 10, padV: 5) {
                    s.speakQuickGroup(ui: ui, g, chapterTitle)
                }
                TTextBtn(text: mastered ? "✓ 已掌握" : "标记掌握",
                         bg: mastered ? s.greenC : .clear,
                         fg: mastered ? .white : s.textC, radius: 8, fontSize: 11,
                         borderW: 1, borderColor: mastered ? s.greenC : s.woodLightC, padH: 10, padV: 5) {
                    s.toggleQuickMastered(ci, gi)
                }
            }
            ForEach(Array(g.paragraphs.enumerated()), id: \.offset) { (_, p) in
                if p.kind == "tip" {
                    if !hideTips || s.quickPickShow {
                        Text(p.text)
                            .font(.system(size: s.fs(13)))
                            .foregroundColor(s.woodC)
                            .lineSpacing(max(0, s.fs(21) - s.fs(13) * 1.2))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(10)
                            .background(s.cardDarkC)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                } else {
                    Text(p.text)
                        .font(.system(size: s.fs(14), weight: p.kind == "herb" ? .medium : .regular))
                        .foregroundColor(s.textC)
                        .lineSpacing(max(0, s.fs(22) - s.fs(14) * 1.2))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if hideTips && !s.quickPickShow && s.quickGroupHasTips(g) {
                Text("先在心里回想，再点这里显示口诀 / 联想")
                    .font(.system(size: s.fs(13), weight: .bold))
                    .foregroundColor(s.woodC)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(s.cardDarkC)
                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(s.woodLightC, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .onTapGesture { s.quickPickShow = true }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(s.cardC)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodLightC, lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - 快快记
struct QuickMemoryView: View {
    @EnvironmentObject var s: AppStore
    @ObservedObject var ui: HerbModel

    var body: some View {
        VStack(spacing: 12) {
            TInputField(placeholder: "搜索药名、功效或口诀，如：麻黄、发汗、疏肝…",
                        text: Binding(get: { s.quickKw }, set: { v in
                            s.quickKw = v
                            if !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && s.quickPickCi >= 0 {
                                s.quickPickCi = -1; s.quickPickGi = -1; s.quickPickShow = false
                            }
                        }),
                        height: 44, fontSize: 14)

            TtsBarView(ui: ui)

            if s.quickChapters.isEmpty {
                Text("口诀数据加载失败，请点下面按钮重试")
                    .font(.system(size: 14))
                    .foregroundColor(s.subC)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(16)
                    .background(s.cardDarkC)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                TTextBtn(text: "重新加载口诀", bg: s.greenC, fg: .white, radius: 10, fontSize: 13, padH: 16, padV: 9) {}
            } else if s.quickPickCi >= 0 && s.quickPickGi >= 0 && s.quickPickCi < s.quickChapters.count
                        && s.quickPickGi < s.quickChapters[s.quickPickCi].groups.count {
                let ci = s.quickPickCi
                let gi = s.quickPickGi
                let ch = s.quickChapters[ci]
                let g = ch.groups[gi]
                HStack(spacing: 8) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("随机抽背").font(.system(size: 16, weight: .bold)).foregroundColor(s.textC)
                        Text("未掌握优先 · 先回忆，再点开核对").font(.system(size: 11)).foregroundColor(s.subC)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    TTextBtn(text: "换一组", bg: s.greenC, fg: .white, radius: 10, fontSize: 12, padH: 10, padV: 6) {
                        s.startQuickPractice()
                    }
                    TTextBtn(text: "退出", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 12,
                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 10, padV: 6) {
                        s.quickPickCi = -1; s.quickPickGi = -1; s.quickPickShow = false
                    }
                }
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        QuickGroupCardView(ui: ui, g: g, chapterTitle: ch.title, ci: ci, gi: gi, showChapter: true, hideTips: true)
                            .id(s.quickPickKey)
                        Text("已掌握 \(s.quickMasteredCount(ci)) / \(ch.groups.count) 组 · 标记掌握后，抽背会优先换到其他组")
                            .font(.system(size: 12))
                            .foregroundColor(s.subC)
                            .lineSpacing(3)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Spacer().frame(height: 16)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !s.quickKw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                quickSearchResults
            } else if s.quickChapterIdx < 0 {
                chapterList
            } else if s.quickChapterIdx < s.quickChapters.count {
                chapterDetail(s.quickChapterIdx)
            } else {
                Spacer(minLength: 0)
            }

            Text("内容来自《中药功效“快快”记忆法简略版》，仅作记忆辅助，功效以教材为准。")
                .font(.system(size: 11))
                .foregroundColor(s.subC)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var quickSearchResults: some View {
        let qk = s.quickKw.trimmingCharacters(in: .whitespacesAndNewlines)
        let terms = qk.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
        var res: [(Int, Int, QuickGroup)] = []
        for (ci, ch) in s.quickChapters.enumerated() {
            for (gi, g) in ch.groups.enumerated() {
                let hay = g.label + " " + g.section + " " + g.paragraphs.map { $0.text }.joined(separator: " ")
                if terms.allSatisfy({ hay.contains($0) }) { res.append((ci, gi, g)) }
            }
        }
        return Group {
            Text("找到 \(res.count) 组")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(s.woodC)
                .frame(maxWidth: .infinity, alignment: .leading)
            if res.isEmpty {
                Text("没有找到匹配的记忆组，试试换个关键词（药名、功效或口诀都行）")
                    .font(.system(size: 13))
                    .foregroundColor(s.subC)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(s.cardDarkC)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        ForEach(Array(res.enumerated()), id: \.offset) { (_, item) in
                            QuickGroupCardView(ui: ui, g: item.2, chapterTitle: s.quickChapters[item.0].title, ci: item.0, gi: item.1, showChapter: true, hideTips: false)
                        }
                        Spacer().frame(height: 10)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var chapterList: some View {
        Group {
            HStack(spacing: 8) {
                Text("共 \(s.quickChapters.count) 章 · \(s.quickTotalGroups) 组口诀")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(s.woodC)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TTextBtn(text: "听未掌握", bg: .clear, fg: s.textC, radius: 10, fontSize: 12, borderW: 1,
                         borderColor: s.woodLightC, padH: 10, padV: 6) {
                    s.startListenUnmastered(ui: ui)
                }
                TTextBtn(text: "随机抽一组", bg: s.greenC, fg: .white, radius: 10, fontSize: 12, padH: 10, padV: 6) {
                    s.startQuickPractice()
                }
            }
            Text("按章节浏览、搜索，或随机抽一组先回忆再核对口诀。")
                .font(.system(size: 11))
                .foregroundColor(s.subC)
                .frame(maxWidth: .infinity, alignment: .leading)
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(Array(s.quickChapters.enumerated()), id: \.offset) { (ci, ch) in
                        Button {
                            s.quickChapterIdx = ci
                            s.saveV10Settings()
                        } label: {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(ch.title).font(.system(size: 15, weight: .bold)).foregroundColor(s.textC)
                                    if !ch.intro.isEmpty {
                                        Text(ch.intro)
                                            .font(.system(size: 12))
                                            .foregroundColor(s.subC)
                                            .lineSpacing(3)
                                            .lineLimit(2)
                                    }
                                    Text("\(ch.groups.count) 组口诀 · 已掌握 \(s.quickMasteredCount(ci))/\(ch.groups.count)")
                                        .font(.system(size: 11))
                                        .foregroundColor(s.woodC)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Text("›").font(.system(size: 24)).foregroundColor(s.woodLightC)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 11)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        if ci != s.quickChapters.count - 1 {
                            HStack { Spacer(minLength: 0); Rectangle().fill(s.dividerC).frame(height: 1).frame(maxWidth: .infinity); Spacer(minLength: 0) }
                                .padding(.horizontal, 14)
                        }
                    }
                    Spacer().frame(height: 10)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .glassCard(s, radius: 14)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func chapterDetail(_ ci: Int) -> some View {
        let ch = s.quickChapters[ci]
        return Group {
            HStack(spacing: 10) {
                TTextBtn(text: "← 全部章节", bg: s.cardC, fg: s.textC, radius: 8, fontSize: 12,
                         borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 10, padV: 6) {
                    s.quickChapterIdx = -1
                    s.saveV10Settings()
                }
                Text(ch.title)
                    .font(.system(size: s.fs(17), weight: .bold))
                    .foregroundColor(s.textC)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !ch.intro.isEmpty {
                Text(ch.intro)
                    .font(.system(size: 12))
                    .foregroundColor(s.subC)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack(spacing: 8) {
                Text("已掌握 \(s.quickMasteredCount(ci)) / \(ch.groups.count) 组")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(s.woodC)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TTextBtn(text: "听本章", bg: .clear, fg: s.woodC, radius: 10, fontSize: 12, borderW: 1,
                         borderColor: s.goldC, padH: 10, padV: 6) {
                    s.startListenChapter(ui: ui, ci)
                }
                TTextBtn(text: "随机抽一组", bg: s.greenC, fg: .white, radius: 10, fontSize: 12, padH: 10, padV: 6) {
                    s.startQuickPractice()
                }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(Array(ch.groups.enumerated()), id: \.offset) { (gi, g) in
                        QuickGroupCardView(ui: ui, g: g, chapterTitle: ch.title, ci: ci, gi: gi, showChapter: false, hideTips: false)
                    }
                    Spacer().frame(height: 10)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}
