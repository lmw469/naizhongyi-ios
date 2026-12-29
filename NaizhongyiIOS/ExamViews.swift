import SwiftUI

// MARK: - 模拟考试设置
struct ExamSetupView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("模拟考试设置")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(s.textC)

                HStack(alignment: .center) {
                    Text("考试范围").font(.system(size: 13, weight: .bold)).foregroundColor(s.woodC)
                    Text(s.examScopeSummary())
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(s.accentC)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .trailing)
                        .padding(.leading, 8)
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        scopeChip("全卷", sel: s.examScopeIdxs.isEmpty, borderW: s.darkMode ? 1 : 2) {
                            s.examScopeIdxs = []
                            s.examSetupTip = ""
                        }
                        ForEach(Array(s.chapters.enumerated()), id: \.offset) { (idx, ch) in
                            let sel = s.examScopeIdxs.contains(idx)
                            let title = ch.title.count > 10 ? String(ch.title.prefix(10)) + "…" : ch.title
                            scopeChip((sel ? "✓ " : "") + title, sel: sel, borderW: s.darkMode ? 1 : 2) {
                                s.examSetupTip = ""
                                if sel {
                                    s.examScopeIdxs = s.examScopeIdxs.filter { $0 != idx }
                                } else {
                                    s.examScopeIdxs = (s.examScopeIdxs + [idx]).sorted()
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }
                .frame(height: 40)

                Text("可多选章节；再点已选章节可取消，未选任何章节时按全卷随机。")
                    .font(.system(size: 12))
                    .foregroundColor(s.subC)

                Text("题型筛选").font(.system(size: 13, weight: .bold)).foregroundColor(s.woodC)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(["全部", "A", "B", "D", "X", "判断"], id: \.self) { kind in
                            let sel = kind == "全部" ? s.examTypes.isEmpty : s.examTypes.contains(kind)
                            scopeChip(s.quizTypeTextOf(kind), sel: sel, borderW: s.darkMode ? 1 : 1.5) {
                                s.examSetupTip = ""
                                if kind == "全部" {
                                    s.examTypes = []
                                } else if s.examTypes.contains(kind) {
                                    s.examTypes = s.examTypes.filter { $0 != kind }
                                } else {
                                    s.examTypes.append(kind)
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                }

                Text("可多选题型；未选具体题型时等于全部题型，再点已选题型可取消。")
                    .font(.system(size: 12))
                    .foregroundColor(s.subC)

                Text("题目来源").font(.system(size: 13, weight: .bold)).foregroundColor(s.woodC)

                HStack(spacing: 8) {
                    ForEach(["全部", "未做", "错题", "收藏"], id: \.self) { src in
                        let sel = s.examSource == src
                        scopeChip(src, sel: sel, borderW: s.darkMode ? 1 : 1.5) {
                            s.examSource = src
                            s.examSetupTip = ""
                        }
                    }
                }

                Text("来源与章节、题型同时满足。")
                    .font(.system(size: 12))
                    .foregroundColor(s.subC)

                if !s.examSetupTip.isEmpty {
                    Text(s.examSetupTip)
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(s.darkMode ? s.accentLightC : s.wrongTextC)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                HStack(spacing: 10) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("题目数").font(.system(size: 12, weight: .bold)).foregroundColor(s.woodC)
                        TInputField(placeholder: "30", text: Binding(get: { s.examCount }, set: { s.examCount = $0 }),
                                    height: 42, fontSize: 14, radius: 10, bg: s.cardC, keyboard: .numberPad)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("限时（分钟）").font(.system(size: 12, weight: .bold)).foregroundColor(s.woodC)
                        TInputField(placeholder: "30", text: Binding(get: { s.examTimeMin }, set: { s.examTimeMin = $0 }),
                                    height: 42, fontSize: 14, radius: 10, bg: s.cardC, keyboard: .numberPad)
                    }
                }

                TTextBtn(text: "开始考试", bg: s.greenC, fg: .white, radius: 12, fontSize: 15, height: 48, fillWidth: true) {
                    s.startExam()
                }
                TTextBtn(text: "返回练习", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                         borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 42, fillWidth: true) {
                    s.examMode = 0
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 16)
        }
    }

    private func scopeChip(_ text: String, sel: Bool, borderW: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text)
                .font(.system(size: 12, weight: sel ? .bold : .medium))
                .foregroundColor(sel ? .white : s.textC)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(sel ? s.greenC : s.cardC)
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(s.woodLightC, lineWidth: borderW))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 模拟考试进行中
struct ExamRunView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        let dangerText = s.darkMode ? Color(hex: 0xF3F5F4) : Color(hex: 0xD40000)
        VStack(spacing: 12) {
            HStack {
                Text("模拟考试 \(s.examPos + 1) / \(s.examChL.count)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(s.dangerC)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                Spacer(minLength: 0)
                Text("剩余 " + timeText)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(dangerText)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    if let q = s.examCurQ() {
                        let multi = s.examIsMulti()
                        Text(q.type + (multi ? "（多选）" : ""))
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(s.woodC)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(q.stem)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundColor(s.textC)
                            .lineSpacing(5)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        VStack(spacing: 9) {
                            ForEach(Array(q.options.enumerated()), id: \.offset) { (oi, opt) in
                                examOption(q: q, oi: oi, opt: opt, multi: multi)
                            }
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 4)
                .padding(.bottom, 16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            HStack(spacing: 12) {
                TTextBtn(text: "答题卡", bg: s.darkGreenC, fg: .white, radius: 10, fontSize: 14, borderW: 2,
                         borderColor: s.goldC, height: 42, fillWidth: true) {
                    s.examSaveCurrent()
                    s.showExamCard = true
                }
                let marked = s.examMarked.contains(s.examPos)
                TTextBtn(text: marked ? "取消标记" : "标记本题", bg: marked ? s.dangerC : s.cardC, fg: marked ? .white : s.textC,
                         radius: 10, fontSize: 14, borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 42, fillWidth: true) {
                    if marked {
                        s.examMarked = s.examMarked.filter { $0 != s.examPos }
                    } else {
                        s.examMarked.append(s.examPos)
                    }
                }
            }
            .padding(.horizontal, 18)

            HStack(spacing: 12) {
                TTextBtn(text: "上一题", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                         borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 44, fillWidth: true) {
                    s.examSaveCurrent()
                    if s.examPos > 0 { s.examPos -= 1 }
                    s.examLoadPos(s.examPos)
                }
                TTextBtn(text: "下一题", bg: s.greenC, fg: .white, radius: 10, fontSize: 14, borderW: 2,
                         borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 44, fillWidth: true) {
                    s.examSaveCurrent()
                    if s.examPos + 1 < s.examChL.count { s.examPos += 1 }
                    s.examLoadPos(s.examPos)
                }
            }
            .padding(.horizontal, 18)

            TTextBtn(text: "交卷", bg: s.dangerC, fg: .white, radius: 12, fontSize: 15, height: 48, fillWidth: true) {
                s.requestExamFinish()
            }
            .padding(.horizontal, 18)
            Spacer().frame(height: 2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private var timeText: String {
        let left = max(s.examLeft, 0)
        let mm = left / 60
        let ss = left % 60
        return String(format: "%02d:%02d", mm, ss)
    }

    private func examOption(q: QuizQ, oi: Int, opt: String, multi: Bool) -> some View {
        let letter = s.quizOptionLetter(q, oi, opt)
        let sel = s.examPicked.contains(letter)
        return Button {
            if multi {
                if sel { s.examPicked = s.examPicked.filter { $0 != letter } } else { s.examPicked.append(letter) }
            } else {
                s.examPicked = [letter]
            }
        } label: {
            HStack(spacing: 10) {
                Text(oi < 26 ? String(UnicodeScalar(65 + oi) ?? UnicodeScalar(65)!) + "." : "")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(s.woodC)
                    .frame(width: 28, alignment: .center)
                Text(opt)
                    .font(.system(size: 15))
                    .foregroundColor(s.textC)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(sel ? s.pickedBgC : s.cardC)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 2))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 考试结果
struct ExamResultView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        let sc = s.examScore()
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("考试结果").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                Text("得分 \(sc.right) / \(sc.total)（\(sc.pct)%）")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(s.accentC)
                Text("各章节：" + s.examChapterStats())
                    .font(.system(size: 13))
                    .foregroundColor(s.textC)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                Text("各题型：" + s.examTypeStats())
                    .font(.system(size: 13))
                    .foregroundColor(s.textC)
                    .lineSpacing(4)
                Text("已答 \(s.examAnsweredCount()) 题 · 未答 \(s.examChL.count - s.examAnsweredCount()) 题")
                    .font(.system(size: 13))
                    .foregroundColor(s.textC)
                    .lineSpacing(4)
                Text("错题已自动进入错题本，相关中药卡已标记重点。")
                    .font(.system(size: 12))
                    .foregroundColor(s.subC)
                TTextBtn(text: "只练本次错题", bg: s.dangerC, fg: .white, radius: 10, fontSize: 14, height: 44, fillWidth: true) {
                    s.examMode = 0
                    s.wrongOnly = true
                    s.wrongAll = false
                    s.favOnly = false
                    s.quizHideDone = false
                    s.qIdx = 0
                    s.clearHold()
                    s.clearQuizAnswerState()
                }
                TTextBtn(text: "返回练习", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                         borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 44, fillWidth: true) {
                    s.examMode = 0
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - 考试答题卡
struct ExamCardOverlay: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if s.showExamCard {
            GeometryReader { geo in
                ZStack {
                    Color.black.opacity(0.533).ignoresSafeArea()
                    let ans = s.examAnsweredCount()
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("考试答题卡").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                                Text("共 \(s.examChL.count) 题 · 已答 \(ans) · 未答 \(s.examChL.count - ans)")
                                    .font(.system(size: 12))
                                    .foregroundColor(s.subC)
                            }
                            Spacer(minLength: 0)
                            MiniPill(text: "关闭", bg: s.cardDarkC, fg: s.woodC, fontSize: 13, padH: 10, padV: 6, radius: 8) {
                                s.showExamCard = false
                            }
                        }
                        HStack(spacing: 12) {
                            LegendDot(color: s.cardC, bordered: true, label: "未答")
                            LegendDot(color: s.greenC, label: "已答")
                            LegendDot(color: s.darkGreenC, label: "当前题")
                            LegendDot(color: s.dangerC, label: "★标记")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        ScrollView {
                            VStack(spacing: 8) {
                                ForEach(Array(stride(from: 0, to: s.examChL.count, by: 5)), id: \.self) { start in
                                    HStack(spacing: 8) {
                                        ForEach(Array(start..<min(start + 5, s.examChL.count)), id: \.self) { pos in
                                            examCell(pos: pos)
                                        }
                                        if s.examChL.count - start < 5 {
                                            ForEach(0..<(5 - min(5, s.examChL.count - start)), id: \.self) { _ in
                                                Color.clear.frame(maxWidth: .infinity)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    .padding(16)
                    .frame(width: geo.size.width * 0.9, height: geo.size.height * 0.72, alignment: .top)
                    .modalGlass(s, radius: 16)
                }
            }
            .ignoresSafeArea()
        }
    }

    private func examCell(pos: Int) -> some View {
        let cur = pos == s.examPos
        let marked = s.examMarked.contains(pos)
        let answered = s.examAnswered(pos)
        let bg: Color = cur ? s.darkGreenC : (marked ? s.dangerC : (answered ? s.greenC : s.cardC))
        let fg: Color = (cur || answered) ? .white : s.textC
        return Button {
            s.examSaveCurrent()
            if pos >= 0 && pos < s.examChL.count {
                s.examPos = pos
                s.examLoadPos(pos)
            }
            s.showExamCard = false
        } label: {
            Text((marked ? "★" : "") + "\(pos + 1)")
                .font(.system(size: 13, weight: .bold))
                .foregroundColor(fg)
                .frame(maxWidth: .infinity)
                .frame(height: 38)
                .background(bg)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(cur ? (s.darkMode ? Color(hex: 0x8FB3A4) : Color(hex: 0xD40000)) : s.woodLightC, lineWidth: cur ? 2 : 1.5))
                .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 交卷确认
struct ExamConfirmOverlay: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if s.showExamConfirm {
            ModalLayer(onTapOutside: {}) {
                VStack(alignment: .leading, spacing: 14) {
                    Text("交卷提醒").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC).frame(maxWidth: .infinity, alignment: .leading)
                    Text("还有 \(s.examChL.count - s.examAnsweredCount()) 题未答，确认交卷？")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(s.darkMode ? s.accentLightC : s.wrongTextC)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 12) {
                        TTextBtn(text: "继续答题", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                                 borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 44, fillWidth: true) {
                            s.showExamConfirm = false
                        }
                        TTextBtn(text: "确认交卷", bg: s.dangerC, fg: .white, radius: 10, fontSize: 14, height: 44, fillWidth: true) {
                            s.showExamConfirm = false
                            s.finishExamUi()
                        }
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .modalGlass(s, radius: 16)
                .padding(.horizontal, 24)
            }
        }
    }
}
