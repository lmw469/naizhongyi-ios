import SwiftUI

// MARK: - 复习页
struct ReviewView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        let due = s.dueCardsFor()
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("温故知新").font(.system(size: 24, weight: .bold)).foregroundColor(s.textC)
                    Text(subtitle(dueCount: due.count)).font(.system(size: 12)).foregroundColor(s.subC)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)

            HStack(spacing: 0) {
                ForEach(0..<2, id: \.self) { i in
                    let sel = s.reviewMode == i
                    Button {
                        s.reviewMode = i
                        if i == 0 { s.duePos = 0; s.flipped = false }
                    } label: {
                        Text(i == 0 ? "闪卡复习" : "随机抽背")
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
            .padding(.horizontal, 18)

            if s.reviewMode == 0 {
                flashcardMode(due: due)
            } else {
                randomQuizMode
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func subtitle(dueCount: Int) -> String {
        if s.reviewMode == 0 {
            return s.dueDeck == "今日所学" ? "今日所学 \(dueCount) 张" : "今日待复习 \(dueCount) 张"
        }
        if s.quizRunning {
            return s.quizPos < s.quizCards.count ? "随机抽背进行中 · 第 \(s.quizPos + 1)/\(s.quizCards.count) 张" : "随机抽背已完成"
        }
        return "按所选范围随机抽背"
    }

    // MARK: 闪卡复习
    @ViewBuilder
    private func flashcardMode(due: [Card]) -> some View {
        Button {
            s.showReviewDeckSheet = true
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text("牌组").font(.system(size: 11, weight: .bold)).foregroundColor(s.woodC)
                        if s.reviewOnlyKey {
                            Text("仅重点")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(s.darkGreenC)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                    Text(s.dueDeck)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(s.textC)
                        .lineLimit(1)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Text("切换 ›").font(.system(size: 13, weight: .bold)).foregroundColor(s.accentC)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(s.cardC)
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 18)

        if !due.isEmpty {
            let idx = ((s.duePos % due.count) + due.count) % due.count
            let c = due[idx]
            VStack(spacing: 0) {
                flashcard(c)
                Spacer(minLength: 0)
                if !s.flipped {
                    TTextBtn(text: "查看答案", bg: s.greenC, fg: .white, radius: 12, fontSize: 16, borderW: 2,
                             borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 48, fillWidth: true) {
                        s.flipped = true
                    }
                } else {
                    HStack(spacing: 10) {
                        TGradeBtn(title: "忘记", sub: "1分钟后",
                                  bg: s.darkMode ? Color(hex: 0x16181A) : SV_RED,
                                  borderCol: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x8C3222),
                                  subCol: s.darkMode ? Color(hex: 0xF3F5F4) : Color(hex: 0xF5DDD7)) {
                            s.flipped = false
                            s.gradeCard(c, 0)
                        }
                        TGradeBtn(title: "模糊", sub: "稍后巩固",
                                  bg: s.darkMode ? Color(hex: 0x26423A) : SV_GOLD,
                                  borderCol: s.darkMode ? Color(hex: 0x8FB3A4) : Color(hex: 0xA36B1C),
                                  subCol: s.darkMode ? Color(hex: 0xB6CCC2) : Color(hex: 0xFFF3D6)) {
                            s.flipped = false
                            s.gradeCard(c, 1)
                        }
                        TGradeBtn(title: "认识", sub: fmtDays(EBB_DAYS[min(c.level + 1, 7)]) + "天后",
                                  bg: s.greenC,
                                  borderCol: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627),
                                  subCol: s.darkMode ? Color(hex: 0xB6CCC2) : Color(hex: 0xE4F2DC)) {
                            s.flipped = false
                            s.gradeCard(c, 2)
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        } else {
            VStack(spacing: 14) {
                Text(s.dueDeck == "今日所学" ? "今天还没有学过卡片" : "今日复习已全部完成")
                    .font(.system(size: 19, weight: .bold))
                    .foregroundColor(s.woodC)
                HStack(spacing: 10) {
                    TTextBtn(text: "刷新队列", bg: s.woodC, fg: .white, radius: 10, fontSize: 14, padH: 16, padV: 10) {
                        s.duePos = 0
                        s.flipped = false
                    }
                    TTextBtn(text: "再来一轮", bg: s.greenC, fg: .white, radius: 10, fontSize: 14, padH: 16, padV: 10) {
                        s.duePos = 0
                        s.flipped = false
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func flashcard(_ c: Card) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                HStack(spacing: 6) {
                    if c.isKey {
                        Text("重点")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(s.darkGreenC)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    Text(c.deck + " · " + c.tag)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(s.textC)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(s.cardDarkC)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                Spacer(minLength: 0)
                Text("Lv.\(c.level)").font(.system(size: 12, weight: .bold)).foregroundColor(s.subC)
            }
            Rectangle().fill(s.dividerC).frame(height: 1).padding(.vertical, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    Text(s.flipped ? c.answer : c.question)
                        .font(.system(size: s.fs(s.flipped ? 15 : 20), weight: .medium))
                        .foregroundColor(s.textC)
                        .lineSpacing(s.flipped ? max(0, s.fs(25) - s.fs(15) * 1.2) : max(0, s.fs(31) - s.fs(20) * 1.2))
                        .multilineTextAlignment(s.flipped ? .leading : .center)
                        .frame(maxWidth: .infinity, alignment: s.flipped ? .leading : .center)
                    if s.flipped && !c.needling.isEmpty {
                        Text(c.needling)
                            .font(.system(size: s.fs(13)))
                            .foregroundColor(s.amberTextC)
                            .lineSpacing(max(0, s.fs(21) - s.fs(13) * 1.2))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(s.amberBgC)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.darkMode ? Color(hex: 0x3F6458) : SV_GOLD, lineWidth: 1.5))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            Text(s.flipped ? "点击下方记录掌握程度" : "轻触卡片翻转查看")
                .font(.system(size: 12))
                .foregroundColor(s.subC)
                .padding(.top, 8)
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .frame(height: 340)
        .contentShape(Rectangle())
        .onTapGesture { s.flipped.toggle() }
        .glassCard(s, radius: 16)
    }

    // MARK: 随机抽背
    @ViewBuilder
    private var randomQuizMode: some View {
        if !s.quizRunning {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("抽背准备").font(.system(size: 14, weight: .bold)).foregroundColor(s.textC)
                            Spacer(minLength: 0)
                            Text("题池 \(s.quizPoolCards().count) 张")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(s.accentC)
                        }
                        Button {
                            s.showQuizScopeSheet = true
                        } label: {
                            HStack(spacing: 10) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(s.quizRangeSummary())
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(s.textC)
                                        .lineLimit(1)
                                    Text("\(s.selDecks.count)/\(s.selectableDecks.count) 个牌组 · " +
                                         (s.quizCountN == "全部" ? "抽全部" : "抽 \(s.quizCountN) 张") + " · " +
                                         (s.quizOnlyKey ? "仅重点" : "不限重点"))
                                        .font(.system(size: 11))
                                        .foregroundColor(s.subC)
                                        .lineLimit(1)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Text("修改范围 ›").font(.system(size: 13, weight: .bold)).foregroundColor(s.accentC)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 10)
                            .background(s.cardDarkC)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        HStack(spacing: 8) {
                            ForEach(["5", "10", "20", "全部"], id: \.self) { n in
                                let sel = s.quizCountN == n
                                TTextBtn(text: n, bg: sel ? s.greenC : s.cardC, fg: sel ? .white : s.textC, radius: 10, fontSize: 13,
                                         borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, height: 38, fillWidth: true) {
                                    s.quizCountN = n
                                }
                            }
                        }
                        HStack {
                            Text("仅抽背重点穴位").font(.system(size: 13)).foregroundColor(s.textC)
                            Spacer(minLength: 0)
                            TTextBtn(text: s.quizOnlyKey ? "已开启" : "未开启",
                                     bg: s.quizOnlyKey ? s.darkGreenC : s.cardDarkC,
                                     fg: s.quizOnlyKey ? .white : s.textC, radius: 8, fontSize: 12,
                                     borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 12, padV: 6) {
                                s.quizOnlyKey.toggle()
                            }
                        }
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassCard(s, radius: 14)

                    if !s.quizTip.isEmpty {
                        Text(s.quizTip).font(.system(size: 13)).foregroundColor(s.wrongTextC)
                    }
                    TTextBtn(text: "开始随机抽背", bg: s.greenC, fg: .white, radius: 12, fontSize: 16, borderW: 2,
                             borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 48, fillWidth: true) {
                        s.startRandomQuiz()
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 20)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if s.quizPos < s.quizCards.count {
            let c = s.quizCards[s.quizPos]
            VStack(spacing: 12) {
                HStack {
                    Text("进度 \(s.quizPos + 1) / \(s.quizCards.count)")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(s.woodC)
                    Spacer(minLength: 0)
                    TTextBtn(text: "结束", bg: s.cardDarkC, fg: s.subC, radius: 8, fontSize: 12, borderW: 1,
                             borderColor: s.woodLightC, padH: 12, padV: 5) {
                        s.quizRunning = false
                    }
                }
                VStack(alignment: .leading, spacing: 12) {
                    Text(s.quizFlip ? c.answer : c.question)
                        .font(.system(size: s.fs(s.quizFlip ? 15 : 20)))
                        .foregroundColor(s.textC)
                        .lineSpacing(max(0, s.fs(27) - s.fs(15) * 1.2))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if s.quizFlip && !c.needling.isEmpty {
                        Text(c.needling)
                            .font(.system(size: s.fs(13)))
                            .foregroundColor(s.amberTextC)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(12)
                            .background(s.amberBgC)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .frame(height: 320)
                .contentShape(Rectangle())
                .onTapGesture { s.quizFlip.toggle() }
                .glassCard(s, radius: 16)
                Spacer(minLength: 0)
                HStack(spacing: 12) {
                    TTextBtn(text: s.quizFlip ? "看题" : "看答案",
                             bg: s.quizFlip ? s.cardC : s.greenC,
                             fg: s.quizFlip ? s.textC : .white, radius: 10, fontSize: 14,
                             borderW: s.quizFlip ? (s.darkMode ? 1 : 1.5) : 1.5,
                             borderColor: s.quizFlip ? s.woodLightC : s.greenC, height: 46, fillWidth: true) {
                        s.quizFlip.toggle()
                    }
                    TTextBtn(text: s.quizPos + 1 == s.quizCards.count ? "完成" : "下一题",
                             bg: s.quizFlip ? s.greenC : s.cardC,
                             fg: s.quizFlip ? .white : s.textC, radius: 10, fontSize: 14,
                             borderW: s.quizFlip ? 2 : (s.darkMode ? 1 : 1.5),
                             borderColor: s.quizFlip ? Color(hex: 0x3B6627) : s.woodLightC, height: 46, fillWidth: true) {
                        s.markLearnedToday(c.id)
                        s.recordStudy()
                        s.quizPos += 1
                        s.quizFlip = false
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        } else {
            VStack(spacing: 14) {
                Text("抽背完成").font(.system(size: 22, weight: .bold)).foregroundColor(s.woodC)
                TTextBtn(text: "返回", bg: s.greenC, fg: .white, radius: 10, fontSize: 14, padH: 16, padV: 10) {
                    s.quizRunning = false
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

struct TGradeBtn: View {
    let title: String
    let sub: String
    let bg: Color
    let borderCol: Color
    let subCol: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(title).font(.system(size: 15, weight: .bold)).foregroundColor(.white)
                Text(sub).font(.system(size: 11)).foregroundColor(subCol)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(bg)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(borderCol, lineWidth: 2))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 牌组与筛选弹层
struct ReviewDeckSheet: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if s.showReviewDeckSheet {
            BottomSheet(onClose: { s.showReviewDeckSheet = false }) {
                VStack(spacing: 12) {
                    HStack {
                        Text("牌组与筛选").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                        Spacer(minLength: 0)
                        TTextBtn(text: "完成", bg: s.cardDarkC, fg: s.textC, radius: 10, fontSize: 13, borderW: 1,
                                 borderColor: s.woodLightC, padH: 12, padV: 6) {
                            s.showReviewDeckSheet = false
                        }
                    }
                    Button {
                        s.reviewOnlyKey.toggle()
                        s.duePos = 0
                        s.flipped = false
                    } label: {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("仅看重点").font(.system(size: 14, weight: .bold)).foregroundColor(s.textC)
                                Text("开启后只复习重点卡片").font(.system(size: 11)).foregroundColor(s.subC)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            Text(s.reviewOnlyKey ? "已开启" : "未开启")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(s.reviewOnlyKey ? .white : s.textC)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(s.reviewOnlyKey ? s.darkGreenC : s.cardC)
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(s.cardDarkC)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)

                    ScrollView {
                        VStack(spacing: 8) {
                            let decks = (["全部", "今日所学"] + s.selectableDecks).reduce(into: [String]()) { acc, d in
                                if !acc.contains(d) { acc.append(d) }
                            }
                            ForEach(decks, id: \.self) { deck in
                                let sel = s.dueDeck == deck
                                Button {
                                    s.dueDeck = deck
                                    s.duePos = 0
                                    s.flipped = false
                                } label: {
                                    HStack {
                                        Text(deck)
                                            .font(.system(size: 14, weight: sel ? .bold : .medium))
                                            .foregroundColor(sel ? .white : s.textC)
                                            .lineLimit(2)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        Text(sel ? "✓ 当前" : "").font(.system(size: 12, weight: .bold)).foregroundColor(.white)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                    .background(sel ? s.greenC : s.cardDarkC)
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(sel ? s.greenC : s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.bottom, 6)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    TTextBtn(text: "完成", bg: s.greenC, fg: .white, radius: 12, fontSize: 15,
                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.darkMode ? s.greenC : Color(hex: 0x3B6627), height: 44, fillWidth: true) {
                        s.showReviewDeckSheet = false
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }
}

// MARK: - 抽背范围弹层
struct QuizDeckSheet: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if s.showQuizScopeSheet {
            BottomSheet(onClose: { s.showQuizScopeSheet = false }) {
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("抽背范围").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                            Text("已选 \(s.selDecks.count)/\(s.selectableDecks.count) 个牌组 · 题池 \(s.quizPoolCards().count) 张")
                                .font(.system(size: 12))
                                .foregroundColor(s.subC)
                        }
                        Spacer(minLength: 0)
                        TTextBtn(text: "完成", bg: s.cardDarkC, fg: s.textC, radius: 10, fontSize: 13, borderW: 1,
                                 borderColor: s.woodLightC, padH: 12, padV: 6) {
                            s.showQuizScopeSheet = false
                        }
                    }
                    ScrollView {
                        VStack(spacing: 8) {
                            ForEach(s.selectableDecks, id: \.self) { deck in
                                let sel = s.selDecks.contains(deck)
                                Button {
                                    if sel {
                                        s.selDecks = s.selDecks.filter { $0 != deck }
                                    } else {
                                        s.selDecks.append(deck)
                                    }
                                } label: {
                                    HStack {
                                        Text(deck)
                                            .font(.system(size: 14, weight: sel ? .bold : .medium))
                                            .foregroundColor(sel ? .white : s.textC)
                                            .lineLimit(2)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        Text(sel ? "✓ 已选" : "未选")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(sel ? .white : s.subC)
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 12)
                                    .background(sel ? s.greenC : s.cardDarkC)
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(sel ? s.greenC : s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.bottom, 6)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    TTextBtn(text: "完成", bg: s.greenC, fg: .white, radius: 12, fontSize: 15,
                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.darkMode ? s.greenC : Color(hex: 0x3B6627), height: 44, fillWidth: true) {
                        s.showQuizScopeSheet = false
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }
}
