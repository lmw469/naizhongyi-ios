import SwiftUI

struct QuizView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        Group {
            switch s.examMode {
            case 1: ExamSetupView()
            case 2: ExamRunView()
            case 3: ExamResultView()
            default: QuizMainView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }
}

// MARK: - 中药习题主界面
struct QuizMainView: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        let poolSize = s.quizPoolSize()
        VStack(spacing: 10) {
            header(poolSize: poolSize)

            if s.showSummary, s.qCh >= 0, s.qCh < s.chapters.count {
                summaryPanel
            }
            if s.showStats {
                statsPanel
            }

            if poolSize == 0 {
                emptyState
            } else if let _ = s.currentQuizQ() {
                questionArea
                HStack(spacing: 12) {
                    TTextBtn(text: "上一题", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                             borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 44, fillWidth: true) {
                        s.prevQuizQuestion()
                    }
                    TTextBtn(text: "下一题", bg: s.greenC, fg: .white, radius: 10, fontSize: 15, borderW: 2,
                             borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 44, fillWidth: true) {
                        s.nextQuizQuestion()
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 14)
            } else {
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    // MARK: 头部
    private func header(poolSize: Int) -> some View {
        HStack(spacing: 8) {
            Button {
                s.showQuizSettings = true
            } label: {
                VStack(alignment: .leading, spacing: 3) {
                    Text(s.quizScopeSummary())
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(s.textC)
                        .lineLimit(1)
                    Text(progressText(poolSize: poolSize))
                        .font(.system(size: 11))
                        .foregroundColor(s.subC)
                    let fs = s.quizFilterSummary()
                    if !fs.isEmpty {
                        Text(fs).font(.system(size: 11, weight: .bold)).foregroundColor(s.woodC)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button {
                s.showQuizSettings = true
            } label: {
                Text("修改范围")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(s.woodC)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(s.darkMode ? s.cardDarkC : s.cardC)
                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .buttonStyle(.plain)

            if poolSize > 0 {
                Button {
                    s.showQuizJump = true
                } label: {
                    Text("答题卡")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(s.goldC)
                        .padding(.horizontal, 11)
                        .padding(.vertical, 7)
                        .background(s.darkMode ? s.cardDarkC : s.cardC)
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.goldC, lineWidth: s.darkMode ? 1 : 1.5))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 18)
        .padding(.top, 2)
    }

    private func progressText(poolSize: Int) -> String {
        let ch = (s.qCh >= 0 && s.qCh < s.chapters.count) ? s.chapters[s.qCh] : nil
        let done = (s.qCh >= 0 && s.qCh < s.chapters.count) ? s.chDone(s.qCh) : 0
        let total = ch?.questions.count ?? 0
        let wrong = (s.qCh >= 0 && s.qCh < s.chapters.count) ? s.chWrong(s.qCh) : 0
        if poolSize > 0 {
            return "第 \(s.currentQuizPoolPos() + 1) / \(poolSize) 题 · 已做 \(done)/\(total)" + (wrong > 0 ? " · 错 \(wrong)" : "")
        }
        return "暂无符合筛选的题目 · 已做 \(done)/\(total)"
    }

    // MARK: 本章提要
    private var summaryPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("本章提要").font(.system(size: 14, weight: .bold)).foregroundColor(s.woodC)
                Spacer(minLength: 0)
                Text("收起")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(s.darkMode ? s.accentLightC : s.wrongTextC)
                    .onTapGesture { s.showSummary = false }
            }
            ScrollView {
                SummaryRowsView(ch: s.chapters[s.qCh])
            }
            .frame(height: 360)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(s.cardC)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 2))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 18)
    }

    // MARK: 学习统计
    private var statsPanel: some View {
        let t = s.statTotals()
        let pct = t.attempts > 0 ? Int((Double(t.correct) * 100.0 / Double(t.attempts)).rounded()) : 0
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text("学习统计").font(.system(size: 15, weight: .bold)).foregroundColor(s.textC)
                Spacer(minLength: 0)
                Text("收起")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(s.darkMode ? s.accentLightC : s.wrongTextC)
                    .onTapGesture { s.showStats = false }
            }
            Text("今日已做：\(t.today) 题　总做题：\(t.attempts) 题　总正确率：\(pct)%")
                .font(.system(size: 13))
                .foregroundColor(s.textC)
                .lineSpacing(3)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("当前最高连续答对：\(t.streakBest) 题　薄弱章节：\(s.weakChapterRank())")
                .font(.system(size: 13))
                .foregroundColor(s.textC)
                .lineSpacing(3)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("待练错题总数：\(s.totalWrong())（连续答对2次自动移出）")
                .font(.system(size: 13))
                .foregroundColor(s.subC)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("数据备份与云端同步请到「我的」中操作。")
                .font(.system(size: 11))
                .foregroundColor(s.subC)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(s, radius: 12, lightBorderW: 2, lightBorder: s.woodLightC)
        .padding(.horizontal, 18)
    }

    // MARK: 空状态
    private var emptyState: some View {
        VStack(spacing: 8) {
            Text(emptyText)
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(s.woodC)
            Text("试试切换题型，或重置筛选条件。")
                .font(.system(size: 13))
                .foregroundColor(s.subC)
            TTextBtn(text: "重置筛选", bg: s.greenC, fg: .white, radius: 10, fontSize: 13, borderW: 2,
                     borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), padH: 16, padV: 9) {
                s.resetQuizFilters()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyText: String {
        if s.favOnly { return "当前筛选下没有已收藏的题目" }
        if s.wrongOnly { return "当前筛选下没有待练错题" }
        if s.quizHideDone { return "当前筛选下没有未做的题" }
        return "当前筛选下没有题目"
    }

    // MARK: 题目区
    private var questionArea: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    questionContent
                    Color.clear.frame(height: 1).id("quizBottom")
                }
                .padding(.horizontal, 18)
                .padding(.top, 2)
                .padding(.bottom, 16)
            }
            .onChange(of: s.showQuizNoteEditor) { _ in
                if s.showQuizNoteEditor { scrollToBottom(proxy) }
            }
            .onChange(of: s.showQuizCorrectionEditor) { _ in
                if s.showQuizCorrectionEditor { scrollToBottom(proxy) }
            }
        }
    }

    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            withAnimation { proxy.scrollTo("quizBottom", anchor: .bottom) }
        }
    }

    @ViewBuilder
    private var questionContent: some View {
        if let q = s.currentQuizQ() {
            let key = s.currentQuizKey()
            let fav = s.quizFavorites.contains(key)
            let multi = s.isMultiQuiz(q)
            let fullyCorrect = s.submitted && s.picked.count == s.ansLetters(q).count && s.picked.allSatisfy { s.ansLetters(q).contains($0) }
            HStack(spacing: 8) {
                Text(q.type + (multi ? "（多选）" : ""))
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(s.woodC)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button {
                    s.toggleFavoriteCurrent()
                } label: {
                    Text(fav ? "★ 已收藏" : "☆ 收藏")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(fav ? .white : s.accentC)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(fav ? s.darkGreenC : s.cardC)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .buttonStyle(.plain)
            }
            Text(q.stem)
                .font(.system(size: s.fs(17), weight: .bold))
                .foregroundColor(s.textC)
                .lineSpacing(max(0, s.fs(27) - s.fs(17) * 1.2))
                .frame(maxWidth: .infinity, alignment: .leading)
            VStack(spacing: 9) {
                ForEach(Array(q.options.enumerated()), id: \.offset) { (oi, opt) in
                    quizOptionRow(q: q, oi: oi, opt: opt)
                }
            }
            if !s.submitted {
                TTextBtn(text: s.picked.isEmpty ? "请先选择答案" : "提交答案（已选 \(s.quizPickedText())）",
                         bg: s.picked.isEmpty ? s.subC : s.greenC, fg: .white, radius: 12, fontSize: 15, borderW: 2,
                         borderColor: s.darkMode ? Color(hex: 0x3F6458) : Color(hex: 0x3B6627), height: 46, fillWidth: true) {
                    s.submitQuiz()
                }
            }
            if s.submitted {
                QuizFeedbackView(q: q, fullyCorrect: fullyCorrect)
            }
        }
    }

    private func quizOptionRow(q: QuizQ, oi: Int, opt: String) -> some View {
        let letter = s.quizOptionLetter(q, oi, opt)
        let isCorrectPick = s.ansLetters(q).contains(letter)
        let isPicked = s.picked.contains(letter)
        let letterColor: Color = s.submitted ? (isCorrectPick ? .white : s.woodC) : (isPicked ? .white : s.woodC)
        let bg: Color = !s.submitted
            ? (isPicked ? s.pickedBgC : s.cardC)
            : (isCorrectPick ? (isPicked ? s.greenC : s.correctBgC) : (isPicked ? s.dangerC : s.cardDarkC))
        return Button {
            s.toggleQuizPick(letter)
        } label: {
            HStack(spacing: 10) {
                Text(oi < 26 ? String(UnicodeScalar(65 + oi) ?? UnicodeScalar(65)!) + "." : "")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(letterColor)
                    .frame(width: 28, alignment: .center)
                Text(opt)
                    .font(.system(size: s.fs(15)))
                    .foregroundColor(s.textC)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if s.submitted && isCorrectPick && !isPicked {
                    Text("漏选")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(s.darkGreenC)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                if s.submitted && !isCorrectPick && isPicked {
                    Text("错选")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(s.dangerC)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(bg)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 作答反馈面板
struct QuizFeedbackView: View {
    @EnvironmentObject var s: AppStore
    let q: QuizQ
    let fullyCorrect: Bool

    var body: some View {
        let key = s.currentQuizKey()
        let note = s.quizNotes[key] ?? ""
        let corr = s.quizCorrections[key]
        VStack(alignment: .leading, spacing: 6) {
            Text(fullyCorrect ? "回答正确" : "回答不正确")
                .font(.system(size: s.fs(14), weight: .bold))
                .foregroundColor(fullyCorrect ? s.accentC : s.dangerTextC)
            Text("你的选择：\(s.quizPickedText())　正确答案：\(s.quizAnswerText())")
                .font(.system(size: s.fs(13)))
                .foregroundColor(s.textC)
                .lineSpacing(max(0, s.fs(21) - s.fs(13) * 1.2))
                .fixedSize(horizontal: false, vertical: true)
            if !s.quizExplain.isEmpty {
                Text("解析：" + s.quizExplain)
                    .font(.system(size: s.fs(13)))
                    .foregroundColor(s.textC)
                    .lineSpacing(max(0, s.fs(21) - s.fs(13) * 1.2))
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if !fullyCorrect && !s.wrongCompareMatches.isEmpty && s.currentWrongCompareIndex >= 0 {
                wrongCompareBlock
            }
            Text(fullyCorrect ? "已记录本次作答；连续答对2次自动移出错题本" : "已加入错题本；连续答对2次自动移出")
                .font(.system(size: 12))
                .foregroundColor(s.subC)
            if !note.isEmpty && !s.showQuizNoteEditor {
                Text("我的笔记：" + note)
                    .font(.system(size: s.fs(13)))
                    .foregroundColor(s.textC)
                    .lineSpacing(max(0, s.fs(21) - s.fs(13) * 1.2))
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            if let corr = corr {
                Text("已记录纠错：" + s.quizCorrectionText(corr))
                    .font(.system(size: 12))
                    .foregroundColor(s.darkMode ? s.accentLightC : s.wrongTextC)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack(spacing: 8) {
                TTextBtn(text: "🔊 朗读解析", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 12,
                         borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 12, padV: 6) {
                    s.speak(s.quizExplain.isEmpty ? s.quizAnswerText() : s.quizExplain)
                }
                TTextBtn(text: note.isEmpty ? "写笔记" : "编辑笔记", bg: s.cardC, fg: s.textC, radius: 12, fontSize: 12,
                         borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 12, padV: 6) {
                    s.openCurrentQuizNote()
                }
                TTextBtn(text: "纠错", bg: s.cardC, fg: s.textC, radius: 12, fontSize: 12,
                         borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, padH: 12, padV: 6) {
                    s.openCurrentQuizCorrection()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if s.showQuizNoteEditor {
                noteEditor
            }
            if s.showQuizCorrectionEditor {
                correctionEditor(corr: corr)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassPanel(s, radius: 12, lightBorderW: 2, lightBorder: s.woodLightC)
    }

    @ViewBuilder
    private var wrongCompareBlock: some View {
        let gi = s.currentWrongCompareIndex
        let pair = (gi >= 0 && gi < s.compare.count) ? s.compare[gi] : nil
        VStack(alignment: .leading, spacing: 8) {
            Text("易混对比：" + s.compareShortName(gi) +
                 (s.wrongCompareMatches.count > 1 ? "（相关 \(s.wrongCompareMatches.count) 组，当前第 \(s.wrongComparePos + 1) 组）" : ""))
                .font(.system(size: s.fs(13), weight: .bold))
                .foregroundColor(s.textC)
                .frame(maxWidth: .infinity, alignment: .leading)
            if s.wrongCompareShowCard, let p = pair {
                CompareCardBodyView(pair: p, title: p.category)
                HStack(spacing: 10) {
                    if s.wrongCompareMatches.count > 1 {
                        TTextBtn(text: "其他匹配组", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                                 borderW: s.darkMode ? 1 : 2, borderColor: s.woodLightC, height: 42, fillWidth: true) {
                            s.wrongComparePos = (s.wrongComparePos + 1) % s.wrongCompareMatches.count
                            s.syncCompareFromGlobal(s.currentWrongCompareIndex)
                        }
                    }
                    TTextBtn(text: "错题联动小测", bg: s.cardC, fg: s.darkMode ? s.accentLightC : s.wrongTextC, radius: 10, fontSize: 14,
                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, height: 42, fillWidth: true) {
                        s.openCompareQuizGlobal(s.currentWrongCompareIndex, fromWrong: true)
                    }
                }
                .frame(maxWidth: .infinity)
            } else {
                TTextBtn(text: "查看易混对比", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 14,
                         borderW: s.darkMode ? 1 : 1.5, borderColor: s.woodLightC, height: 42, fillWidth: true) {
                    s.syncCompareFromGlobal(s.currentWrongCompareIndex)
                    s.wrongCompareShowCard = true
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard(s, radius: 12)
    }

    private var noteEditor: some View {
        VStack(spacing: 8) {
            TAreaField(placeholder: "写下你的理解、易错点或记忆方法...", text: Binding(get: { s.quizNoteDraft }, set: { s.quizNoteDraft = $0 }),
                       height: 96, fontSize: 14, radius: 10, bg: s.cardC)
            HStack(spacing: 8) {
                TTextBtn(text: "保存笔记", bg: s.greenC, fg: .white, radius: 10, fontSize: 12, padH: 12, padV: 6) {
                    s.saveCurrentQuizNote()
                }
                TTextBtn(text: "取消", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 12, padH: 12, padV: 6) {
                    s.showQuizNoteEditor = false
                }
                TTextBtn(text: "清空并删除", bg: .clear, fg: s.darkMode ? s.accentLightC : s.wrongTextC, radius: 10, fontSize: 12, padH: 12, padV: 6) {
                    s.quizNoteDraft = ""
                    s.saveCurrentQuizNote()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
    }

    private func correctionEditor(corr: String?) -> some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                ForEach(["题干有误", "答案有误", "解析不清", "其他"], id: \.self) { cat in
                    let sel = s.quizCorrectionCategory == cat
                    Button {
                        s.quizCorrectionCategory = cat
                        s.quizCorrectionTip = ""
                    } label: {
                        Text(cat)
                            .font(.system(size: 12, weight: sel ? .bold : .medium))
                            .foregroundColor(sel ? .white : s.textC)
                            .padding(.horizontal, 9)
                            .padding(.vertical, 5)
                            .background(sel ? s.dangerC : s.cardC)
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(s.woodLightC, lineWidth: s.darkMode ? 1 : 1.5))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            TAreaField(placeholder: "补充说明（选填；分类为“其他”时必填）", text: Binding(get: { s.quizCorrectionNote }, set: { s.quizCorrectionNote = $0 }),
                       height: 72, fontSize: 14, radius: 10, bg: s.cardC)
            if !s.quizCorrectionTip.isEmpty {
                Text(s.quizCorrectionTip)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(s.darkMode ? s.accentLightC : s.wrongTextC)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack(spacing: 8) {
                TTextBtn(text: "保存纠错", bg: s.dangerC, fg: .white, radius: 10, fontSize: 12, padH: 12, padV: 6) {
                    s.saveCurrentQuizCorrection()
                }
                TTextBtn(text: "取消", bg: s.cardC, fg: s.textC, radius: 10, fontSize: 12, padH: 12, padV: 6) {
                    s.showQuizCorrectionEditor = false
                    s.quizCorrectionTip = ""
                }
                if corr != nil {
                    TTextBtn(text: "删除纠错", bg: s.dangerC, fg: .white, radius: 10, fontSize: 12, padH: 12, padV: 6) {
                        s.deleteCurrentQuizCorrection()
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - 练习设置弹层
struct QuizSettingsSheet: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if s.showQuizSettings {
            BottomSheet(onClose: { s.showQuizSettings = false }) {
                VStack(spacing: 12) {
                    HStack {
                        Text("练习设置").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                        Spacer(minLength: 0)
                        Button {
                            s.showQuizSettings = false
                        } label: {
                            Text("关闭")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(s.textC)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(s.cardDarkC)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            chapterSection
                            typeSection
                            sourceSection
                            optionSection
                            toolSection
                        }
                        .padding(.bottom, 6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    TTextBtn(text: "完成", bg: s.greenC, fg: .white, radius: 12, fontSize: 15,
                             borderW: s.darkMode ? 1 : 1.5, borderColor: s.darkMode ? s.greenC : Color(hex: 0x3B6627), height: 44, fillWidth: true) {
                        s.showQuizSettings = false
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
        }
    }

    private var chapterSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("章节").font(.system(size: 14, weight: .bold)).foregroundColor(s.woodC)
            Button {
                s.quizSettingsChapterOpen.toggle()
            } label: {
                HStack {
                    Text(s.wrongAll ? "全部错题" : ((s.qCh >= 0 && s.qCh < s.chapters.count) ? s.chapters[s.qCh].title : ""))
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(s.textC)
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Text(s.quizSettingsChapterOpen ? "收起" : "更换章节")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(s.woodC)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(s.cardDarkC)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
                .padding(12)
                .background(s.cardC)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if s.quizSettingsChapterOpen {
                ForEach(Array(s.chapters.enumerated()), id: \.offset) { (idx, ch) in
                    let sel = s.qCh == idx && !s.wrongAll
                    Button {
                        s.selectQuizChapter(idx)
                        s.quizSettingsChapterOpen = false
                    } label: {
                        HStack {
                            Text(ch.title)
                                .font(.system(size: 13, weight: sel ? .bold : .medium))
                                .foregroundColor(s.textC)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            let wc = s.chWrong(idx)
                            if wc > 0 {
                                Text("错 \(wc)")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(s.dangerC)
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                    .padding(.trailing, 8)
                            }
                            Text("\(s.chDone(idx))/\(ch.questions.count)")
                                .font(.system(size: 11))
                                .foregroundColor(s.subC)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(sel ? s.cardDarkC : s.cardC)
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(sel ? s.greenC : s.woodLightC, lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var typeSection: some View {
        let kinds = ["全部", "A", "B", "D", "X", "判断"]
        return VStack(alignment: .leading, spacing: 8) {
            Text("题型").font(.system(size: 14, weight: .bold)).foregroundColor(s.woodC)
            ForEach(0..<2, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(0..<3, id: \.self) { col in
                        let kind = kinds[row * 3 + col]
                        let sel = s.quizTypeFilter == kind
                        Button {
                            s.setQuizTypeFilter(kind)
                        } label: {
                            Text(s.quizTypeTextOf(kind))
                                .font(.system(size: 12, weight: sel ? .bold : .medium))
                                .foregroundColor(sel ? .white : s.textC)
                                .frame(maxWidth: .infinity)
                                .frame(height: 36)
                                .background(sel ? s.greenC : s.cardC)
                                .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: 1))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var sourceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("题目来源").font(.system(size: 14, weight: .bold)).foregroundColor(s.woodC)
            ForEach(["全部", "未做", "错题", "收藏", "全部错题"], id: \.self) { kind in
                let sel = s.quizSourceSelected(kind)
                Button {
                    s.setQuizSource(kind)
                } label: {
                    HStack {
                        Text(s.quizSourceLabel(kind))
                            .font(.system(size: 13, weight: sel ? .bold : .medium))
                            .foregroundColor(sel ? .white : s.textC)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        if sel {
                            Text("当前").font(.system(size: 11, weight: .bold)).foregroundColor(.white)
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(sel ? s.greenC : s.cardC)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var optionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("练习选项").font(.system(size: 14, weight: .bold)).foregroundColor(s.woodC)
            if s.plainUndone {
                Button {
                    s.toggleQuizAutoRemoveDone()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("答完移除").font(.system(size: 13, weight: .bold)).foregroundColor(s.textC)
                            Text("只练未做时，答完的题从当前列表移除").font(.system(size: 11)).foregroundColor(s.subC)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        Text(s.quizAutoRemoveDone ? "开" : "关")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(s.quizAutoRemoveDone ? .white : s.textC)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(s.quizAutoRemoveDone ? s.greenC : s.cardDarkC)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(12)
                    .background(s.cardC)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                Text("开启“只练未做”后可设置答完移除。")
                    .font(.system(size: 12))
                    .foregroundColor(s.subC)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var toolSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("更多工具").font(.system(size: 14, weight: .bold)).foregroundColor(s.woodC)
            moreToolRow(s.showSummary ? "本章提要：开" : "本章提要", color: s.textC) { s.showSummary.toggle(); s.showQuizSettings = false }
            moreToolRow(s.showStats ? "学习统计：开" : "学习统计", color: s.textC) { s.showStats.toggle(); s.showQuizSettings = false }
            moreToolRow("模拟考试", color: s.textC) { s.showQuizSettings = false; s.examSetupTip = ""; s.examMode = 1 }
            moreToolRow("重置筛选", color: s.darkMode ? s.accentLightC : s.wrongTextC) { s.resetQuizFilters() }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func moreToolRow(_ label: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label).font(.system(size: 13, weight: .bold)).foregroundColor(color).frame(maxWidth: .infinity, alignment: .leading)
                Text("›").font(.system(size: 16)).foregroundColor(s.subC)
            }
            .padding(12)
            .background(s.cardC)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(s.woodLightC, lineWidth: 1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 答题卡浮层
struct LegendDot: View {
    @EnvironmentObject var s: AppStore
    let color: Color
    var bordered: Bool = false
    let label: String
    var body: some View {
        HStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 12, height: 12)
                if bordered {
                    RoundedRectangle(cornerRadius: 3).stroke(s.woodLightC, lineWidth: 1).frame(width: 12, height: 12)
                }
            }
            Text(label).font(.system(size: 11)).foregroundColor(s.subC)
        }
    }
}

struct QuizJumpOverlay: View {
    @EnvironmentObject var s: AppStore

    var body: some View {
        if s.showQuizJump {
            GeometryReader { geo in
                ZStack {
                    Color.black.opacity(0.533).ignoresSafeArea()
                    let items = s.quizJumpItems()
                    let pos = s.currentQuizPoolPos()
                    VStack(spacing: 12) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("答题卡").font(.system(size: 18, weight: .bold)).foregroundColor(s.textC)
                                Text((s.wrongAll ? "全部错题" : ((s.qCh >= 0 && s.qCh < s.chapters.count) ? s.chapters[s.qCh].title : "")) + " · 共 \(s.quizPoolSize()) 题")
                                    .font(.system(size: 12))
                                    .foregroundColor(s.subC)
                            }
                            Spacer(minLength: 0)
                            MiniPill(text: "关闭", bg: s.cardDarkC, fg: s.woodC, fontSize: 13, padH: 10, padV: 6, radius: 8) {
                                s.showQuizJump = false
                            }
                        }
                        HStack(spacing: 10) {
                            LegendDot(color: s.cardC, bordered: true, label: "未做")
                            LegendDot(color: s.correctBgC, label: "答对")
                            LegendDot(color: s.dangerC, label: "错题")
                            LegendDot(color: s.greenC, label: "已掌握")
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        ScrollView {
                            VStack(spacing: 8) {
                                ForEach(Array(stride(from: 0, to: items.count, by: 5)), id: \.self) { start in
                                    HStack(spacing: 8) {
                                        ForEach(Array(items[start..<min(start + 5, items.count)])) { item in
                                            let cur = item.pos == pos
                                            Button {
                                                s.jumpToQuizItem(item)
                                            } label: {
                                                Text("\(item.pos + 1)")
                                                    .font(.system(size: 13, weight: .bold))
                                                    .foregroundColor(s.quizJumpColor(item))
                                                    .frame(maxWidth: .infinity)
                                                    .frame(height: 38)
                                                    .background(s.quizJumpBg(item))
                                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(cur ? (s.darkMode ? Color(hex: 0x8FB3A4) : Color(hex: 0xD40000)) : s.woodLightC, lineWidth: cur ? 2 : 1.5))
                                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                            }
                                            .buttonStyle(.plain)
                                        }
                                        if items.count - start < 5 {
                                            ForEach(0..<(5 - min(5, items.count - start)), id: \.self) { _ in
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
}
