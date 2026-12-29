import SwiftUI

// MARK: - 今日练习（LearnView）
struct LearnView: View {
    @EnvironmentObject var s: AppStore
    private let modes = ["挖空填空", "易混对比", "中药习题"]

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("今日练习").font(.system(size: 24, weight: .bold)).foregroundColor(s.textC)
                    Text("腧穴 + 中药 · 双教材研习").font(.system(size: 12)).foregroundColor(s.subC)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 18)
            .padding(.top, 14)

            HStack(spacing: 0) {
                ForEach(0..<3, id: \.self) { i in
                    let sel = s.learnMode == i
                    Button {
                        s.learnMode = i
                    } label: {
                        Text(modes[i])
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

            if s.learnMode == 0 && !s.cloze.isEmpty {
                ClozeView()
            } else if s.learnMode == 2 {
                QuizView()
            } else if !s.currentComparePairs.isEmpty {
                CompareView()
            } else {
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

// MARK: - 挖空填空
struct ClozeView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if s.cloze.isEmpty {
            EmptyView()
        } else {
            let list = s.cloze
            let idx = min(max(s.clozeIdx, 0), list.count - 1)
            let item = list[idx]
            let picked = s.clozePick
            VStack(spacing: 12) {
                ScrollView {
                    VStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text(item.deck)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(s.greenC)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                Spacer(minLength: 0)
                                Text("\(idx + 1) / \(list.count)")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(s.subC)
                            }
                            Text(item.title)
                                .font(.system(size: s.fs(21), weight: .bold))
                                .foregroundColor(s.textC)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            clozeSentence(item: item, picked: picked)
                        }
                        .padding(18)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .glassCard(s, radius: 14)

                        VStack(spacing: 9) {
                            ForEach(item.options, id: \.self) { opt in
                                clozeOption(item: item, opt: opt, picked: picked)
                            }
                        }

                        if !picked.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(picked == item.correctWord ? "回答正确" : "正确答案：" + item.correctWord)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundColor(picked == item.correctWord ? s.accentC : s.dangerTextC)
                                Text(item.tip)
                                    .font(.system(size: s.fs(13)))
                                    .foregroundColor(s.textC)
                                    .lineSpacing(3)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .glassPanel(s, radius: 12, lightBorderW: 2, lightBorder: s.woodLightC)
                        }
                    }
                    .padding(.bottom, 4)
                }
                HStack(spacing: 12) {
                    TTextBtn(text: "上一题", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                             borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 44, fillWidth: true) {
                        s.clozeIdx = (idx - 1 + list.count) % list.count
                        s.clozePick = ""
                    }
                    TTextBtn(text: "下一题", bg: s.greenC, fg: .white, radius: 10, fontSize: 15, borderW: 2,
                             borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 44, fillWidth: true) {
                        s.clozeIdx = (idx + 1) % list.count
                        s.clozePick = ""
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 14)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }

    private func clozeSentence(item: Cloze, picked: String) -> some View {
        var att = AttributedString(item.sentenceBefore)
        att.foregroundColor = s.textC
        var blank = AttributedString(picked.isEmpty ? "  _____  " : " \(picked) ")
        blank.foregroundColor = picked.isEmpty ? s.woodC : Color.white
        blank.font = .system(size: s.fs(17), weight: .bold)
        att.append(blank)
        var after = AttributedString(item.sentenceAfter)
        after.foregroundColor = s.textC
        att.append(after)
        return Text(att)
            .font(.system(size: s.fs(17)))
            .lineSpacing(max(0, s.fs(31) - s.fs(17) * 1.2))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func clozeOption(item: Cloze, opt: String, picked: String) -> some View {
        let fg: Color = (!picked.isEmpty && (opt == item.correctWord || picked == opt)) ? .white : s.textC
        let bg: Color = picked.isEmpty ? s.cardC : (opt == item.correctWord ? s.greenC : (picked == opt ? s.dangerC : s.cardDarkC))
        return Button {
            if picked.isEmpty {
                s.clozePick = opt
                s.recordStudy()
                let key = item.title.components(separatedBy: "（").first ?? item.title
                if let match = s.cards.first(where: { $0.question.contains(key) }) {
                    s.markLearnedToday(match.id)
                }
            }
        } label: {
            Text(opt)
                .font(.system(size: s.fs(15), weight: .bold))
                .foregroundColor(fg)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(bg)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 易混对比
struct CompareColumnsView: View {
    @EnvironmentObject var s: AppStore
    let pair: Cmp
    var pad: CGFloat = 16
    var spacing: CGFloat = 10

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            VStack(alignment: .leading, spacing: spacing) {
                Text(pair.leftName)
                    .font(.system(size: s.fs(15), weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(8)
                    .background(s.greenC)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                Text(pair.leftDeck).font(.system(size: 11)).foregroundColor(s.subC)
                Text(pair.leftLoc)
                    .font(.system(size: s.fs(13)))
                    .foregroundColor(s.textC)
                    .lineSpacing(max(0, s.fs(21) - s.fs(13) * 1.2))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(pair.leftSpec)
                    .font(.system(size: s.fs(12), weight: .bold))
                    .foregroundColor(s.accentC)
                    .lineSpacing(max(0, s.fs(19) - s.fs(12) * 1.2))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(pad)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(s, radius: 14)

            VStack(alignment: .leading, spacing: spacing) {
                Text(pair.rightName)
                    .font(.system(size: s.fs(15), weight: .bold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                    .padding(8)
                    .background(s.darkGreenC)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                Text(pair.rightDeck).font(.system(size: 11)).foregroundColor(s.subC)
                Text(pair.rightLoc)
                    .font(.system(size: s.fs(13)))
                    .foregroundColor(s.textC)
                    .lineSpacing(max(0, s.fs(21) - s.fs(13) * 1.2))
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(pair.rightSpec)
                    .font(.system(size: s.fs(12), weight: .bold))
                    .foregroundColor(s.goldC)
                    .lineSpacing(max(0, s.fs(19) - s.fs(12) * 1.2))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(pad)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassCard(s, radius: 14)
        }
    }
}

struct CompareCardBodyView: View {
    @EnvironmentObject var s: AppStore
    let pair: Cmp
    let title: String

    var body: some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(s.woodC)
                .frame(maxWidth: .infinity, alignment: .leading)
            CompareColumnsView(pair: pair, pad: 14, spacing: 8)
            VStack(alignment: .leading, spacing: 6) {
                Text("区分口诀").font(.system(size: 12, weight: .bold)).foregroundColor(s.woodC)
                Text(pair.keyDiff)
                    .font(.system(size: s.fs(14)))
                    .foregroundColor(s.textC)
                    .lineSpacing(max(0, s.fs(23) - s.fs(14) * 1.2))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .glassPanel(s, radius: 12, lightBorderW: 2, lightBorder: s.woodLightC)
        }
        .frame(maxWidth: .infinity)
    }
}

struct CompareView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        let list = s.currentComparePairs
        if list.isEmpty {
            EmptyView()
        } else {
            let idx = min(max(s.compareIndex, 0), list.count - 1)
            let pair = list[idx]
            ScrollView {
                VStack(spacing: 16) {
                    HStack(spacing: 10) {
                        ForEach(0..<2, id: \.self) { cat in
                            let sel = s.compareCategory == cat
                            Button {
                                s.switchCompareCategory(cat)
                            } label: {
                                Text(cat == 0 ? "经络腧穴" : "中药")
                                    .font(.system(size: 12, weight: sel ? .bold : .medium))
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

                    HStack {
                        Text(pair.category).font(.system(size: 12, weight: .bold)).foregroundColor(s.woodC)
                        Spacer(minLength: 0)
                        Text("\(idx + 1) / \(list.count)").font(.system(size: 12, weight: .bold)).foregroundColor(s.subC)
                    }

                    CompareColumnsView(pair: pair, pad: 16, spacing: 10)
                        .padding(.vertical, 8)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("区分口诀").font(.system(size: 12, weight: .bold)).foregroundColor(s.woodC)
                        Text(pair.keyDiff)
                            .font(.system(size: s.fs(14)))
                            .foregroundColor(s.textC)
                            .lineSpacing(max(0, s.fs(23) - s.fs(14) * 1.2))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .glassPanel(s, radius: 12, lightBorderW: 2, lightBorder: s.woodLightC)

                    TTextBtn(text: "做对比小测", bg: s.greenC, fg: .white, radius: 12, fontSize: 15, borderW: 2,
                             borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 46, fillWidth: true) {
                        s.openCompareQuizInCat(isHerb: s.compareCategory == 1, pairIndex: idx, fromWrong: false)
                    }

                    HStack(spacing: 12) {
                        TTextBtn(text: "上一组", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                                 borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 46, fillWidth: true) {
                            s.setCompareIndex(idx - 1)
                        }
                        TTextBtn(text: "下一组", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                                 borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 46, fillWidth: true) {
                            s.recordStudy()
                            s.setCompareIndex(idx + 1)
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

// MARK: - 对比小测浮层
struct CompareQuizOverlay: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if s.compareQuizShow {
            ModalLayer(onTapOutside: {}) {
                VStack(spacing: 12) {
                    header
                    if s.compareQuizFinished {
                        finishedBody
                    } else if !s.compareQuizQs.isEmpty && s.compareQuizQIdx >= 0 && s.compareQuizQIdx < s.compareQuizQs.count {
                        questionBody
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity)
                .modalGlass(s, radius: 16)
                .padding(.horizontal, 16)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("对比小测").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                Text(subtitle).font(.system(size: 12)).foregroundColor(s.subC)
            }
            Spacer(minLength: 0)
            MiniPill(text: "关闭", bg: s.cardDarkC, fg: s.woodC, fontSize: 13, padH: 10, padV: 6, radius: 8) {
                s.closeCompareQuiz()
            }
        }
    }

    private var subtitle: String {
        let pair = s.currentQuizPair
        let base = pair != nil ? plainCompareName(pair!.leftName) + " vs " + plainCompareName(pair!.rightName) : ""
        return base + " · " + (s.compareQuizFromWrong ? "错题联动" : "易混对比")
    }

    private var finishedBody: some View {
        VStack(spacing: 12) {
            Text("得分：\(s.compareQuizScore) / \(s.compareQuizQs.count)")
                .font(.system(size: s.fs(22), weight: .bold))
                .foregroundColor(s.textC)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            Text(s.compareQuizScore == s.compareQuizQs.count ? "全部答对，继续保持。" : "已完成本组对比小测，可返回对比卡再看一遍。")
                .font(.system(size: s.fs(14)))
                .foregroundColor(s.subC)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            TTextBtn(text: "再测一次", bg: s.greenC, fg: .white, radius: 12, fontSize: 15, borderW: 2,
                     borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 46, fillWidth: true) {
                s.restartCompareQuiz()
            }
            HStack(spacing: 12) {
                TTextBtn(text: "关闭", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                         borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 44, fillWidth: true) {
                    s.closeCompareQuiz()
                }
                TTextBtn(text: "返回对比", bg: s.woodC, fg: .white, radius: 10, fontSize: 14, height: 44, fillWidth: true) {
                    s.closeCompareQuiz()
                    if s.compareQuizFromWrong {
                        s.wrongCompareShowCard = true
                    } else {
                        s.tab = 0
                        s.learnMode = 1
                        s.compareCategory = s.compareQuizIsHerb ? 1 : 0
                        let cnt = s.currentComparePairs.count
                        s.compareIndex = min(max(s.compareQuizPairIdx, 0), max(cnt - 1, 0))
                    }
                }
            }
        }
        .padding(.top, 12)
        .frame(maxWidth: .infinity)
    }

    private var questionBody: some View {
        let q = s.compareQuizQs[s.compareQuizQIdx]
        let picked = s.compareQuizPicked
        let pair = s.currentQuizPair
        return VStack(alignment: .leading, spacing: 12) {
            Text("第 \(s.compareQuizQIdx + 1) / \(s.compareQuizQs.count) 题")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(s.subC)
            Text(q.prompt)
                .font(.system(size: s.fs(16), weight: .bold))
                .foregroundColor(s.textC)
                .lineSpacing(max(0, s.fs(25) - s.fs(16) * 1.2))
                .frame(maxWidth: .infinity, alignment: .leading)
            VStack(spacing: 9) {
                ForEach(Array(q.options.enumerated()), id: \.offset) { (oi, opt) in
                    Button {
                        s.answerCompareQuiz(opt)
                    } label: {
                        HStack(alignment: .top, spacing: 8) {
                            Text(String(UnicodeScalar(65 + oi) ?? UnicodeScalar(65)!) + ".")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(!picked.isEmpty ? .white : s.woodC)
                                .frame(width: 24, alignment: .center)
                            Text(opt)
                                .font(.system(size: s.fs(14)))
                                .foregroundColor(s.textC)
                                .lineSpacing(max(0, s.fs(21) - s.fs(14) * 1.2))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .multilineTextAlignment(.leading)
                        }
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(optionBg(oi: oi, opt: opt, q: q, picked: picked))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 2))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
            if !picked.isEmpty {
                Text(picked == q.correct ? "回答正确" : "回答错误，正确答案：" + q.correct)
                    .font(.system(size: s.fs(14), weight: .bold))
                    .foregroundColor(picked == q.correct ? s.accentC : s.dangerTextC)
                    .lineSpacing(3)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if let p = pair {
                    Text("提示：" + p.keyDiff)
                        .font(.system(size: s.fs(13)))
                        .foregroundColor(s.subC)
                        .lineSpacing(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                TTextBtn(text: s.compareQuizQIdx >= s.compareQuizQs.count - 1 ? "查看得分" : "下一题",
                         bg: s.greenC, fg: .white, radius: 12, fontSize: 15, borderW: 2,
                         borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 44, fillWidth: true) {
                    s.nextCompareQuiz()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func optionBg(oi: Int, opt: String, q: CompareQuizQuestion, picked: String) -> Color {
        if picked.isEmpty { return oi % 2 == 0 ? s.cardC : s.cardDarkC }
        if opt == q.correct { return s.greenC }
        if picked == opt { return s.dangerC }
        return s.cardDarkC
    }
}

// MARK: - 本章提要（SummaryRows）
struct SummaryRowsView: View {
    @EnvironmentObject var s: AppStore
    let ch: QuizCh

    var body: some View {
        let lines = sLinesOf(ch.summary, ch.title)
        let avail = max(UIScreen.main.bounds.width - 60 - 2, 200)
        VStack(alignment: .leading, spacing: 6) {
            Text(ch.title)
                .font(.system(size: 17, weight: .bold))
                .foregroundColor(s.summaryTitleC)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("[内容提要]")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(s.summaryTextC)
                .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(Array(lines.enumerated()), id: \.element.id) { (i, b) in
                if b.kind == "heading" {
                    Text(b.text)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(s.summaryTextC)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.top, 8)
                } else if b.kind == "drug" {
                    HStack(alignment: .top, spacing: 4) {
                        Text(b.title).font(.system(size: 14, weight: .bold)).foregroundColor(s.summaryTextC)
                        Text(b.text)
                            .font(.system(size: 14))
                            .foregroundColor(s.summaryTextC)
                            .lineSpacing(4)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.leading, 18)
                } else if b.kind == "thead" {
                    HStack(spacing: 0) {
                        tableCells(b.text, avail: avail, bold: true, color: .white)
                    }
                    .frame(width: avail, alignment: .leading)
                    .background(s.summaryHeadBg)
                    .overlay(Rectangle().stroke(s.woodLightC, lineWidth: 1))
                } else if b.kind == "trow" {
                    let bg: Color = s.darkMode
                        ? (i % 2 == 0 ? Color(hex: 0x1B2620, alpha: 0.18) : Color(hex: 0x141E18, alpha: 0.25))
                        : (i % 2 == 0 ? Color.white : Color(hex: 0xDCDCDC))
                    HStack(spacing: 0) {
                        tableCells(b.text, avail: avail, bold: false, color: s.summaryTextC)
                    }
                    .frame(width: avail, alignment: .leading)
                    .background(bg)
                    .overlay(Rectangle().stroke(s.woodLightC, lineWidth: 1))
                } else {
                    Text(b.text)
                        .font(.system(size: 14))
                        .foregroundColor(s.summaryTextC)
                        .lineSpacing(4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 18)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func tableCells(_ text: String, avail: CGFloat, bold: Bool, color: Color) -> some View {
        let ws: [CGFloat] = [28, 10, 18, 10, 34]
        return ForEach(0..<5, id: \.self) { ci in
            Text(sTableCell(text, ci))
                .font(.system(size: 13, weight: bold ? .bold : .regular))
                .foregroundColor(color)
                .lineSpacing(3)
                .padding(.horizontal, 6)
                .padding(.vertical, 6)
                .frame(width: avail * ws[ci] / 100, alignment: .leading)
        }
    }
}
