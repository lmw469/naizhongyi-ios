import Foundation
import SwiftUI

struct QuizJumpItem: Identifiable {
    let id = UUID()
    var pos: Int
    var ch: Int
    var qi: Int
}

extension AppStore {
    // MARK: 题型
    func quizTypeKeyOf(_ q: QuizQ) -> String {
        let t = q.type
        if t.contains("判断") { return "判断" }
        if t.contains("Ａ型题") || t.contains("A型题") { return "A" }
        if t.contains("Ｂ型题") || t.contains("B型题") { return "B" }
        if t.contains("Ｄ型题") || t.contains("D型题") { return "D" }
        if t.contains("Ｘ型题") || t.contains("X型题") { return "X" }
        return ""
    }

    func quizTypeTextOf(_ k: String) -> String {
        if k == "全部" { return "全部题型" }
        if k == "判断" { return "判断题" }
        return k + "型题"
    }

    var plainUndone: Bool { quizHideDone && !favOnly && !wrongOnly && !wrongAll }

    func clearHold() {
        quizHoldPool = []
        quizHoldChapter = -1
        quizHoldType = ""
    }

    func wrongAllPool() -> [(Int, Int)] {
        var out: [(Int, Int)] = []
        for (c, ch) in chapters.enumerated() {
            for (i, q) in ch.questions.enumerated() {
                if quizTypeFilter != "全部" && quizTypeKeyOf(q) != quizTypeFilter { continue }
                if let st = wrongObj["\(c)|\(i)"], st.wrong > 0, st.rightStreak < 2 {
                    out.append((c, i))
                }
            }
        }
        return out
    }

    func quizIndices() -> [Int] {
        if plainUndone && !quizHoldPool.isEmpty && quizHoldChapter == qCh && quizHoldType == quizTypeFilter {
            return quizHoldPool
        }
        guard qCh >= 0 && qCh < chapters.count else { return [] }
        let ch = chapters[qCh]
        var out: [Int] = []
        for i in ch.questions.indices {
            let q = ch.questions[i]
            if quizTypeFilter != "全部" && quizTypeKeyOf(q) != quizTypeFilter { continue }
            let key = "\(qCh)|\(i)"
            if favOnly && !quizFavorites.contains(key) { continue }
            let st = wrongObj[key]
            if !favOnly {
                if wrongOnly {
                    if !(st != nil && (st?.wrong ?? 0) > 0 && (st?.rightStreak ?? 0) < 2) { continue }
                } else if quizHideDone {
                    if let st = st, st.attempts > 0 { continue }
                }
            }
            out.append(i)
        }
        return out
    }

    func quizPoolSize() -> Int {
        wrongAll ? wrongAllPool().count : quizIndices().count
    }

    func currentQuizPoolPos() -> Int {
        if wrongAll {
            let n = wrongAllPool().count
            return n == 0 ? 0 : min(max(wrongAllPos, 0), n - 1)
        }
        let n = quizIndices().count
        return n == 0 ? 0 : min(max(qIdx, 0), n - 1)
    }

    func currentQuizOrigIdx() -> Int {
        if wrongAll {
            let pool = wrongAllPool()
            if pool.isEmpty { return 0 }
            return pool[min(max(wrongAllPos, 0), pool.count - 1)].1
        }
        let pool = quizIndices()
        if pool.isEmpty { return 0 }
        return pool[min(max(qIdx, 0), pool.count - 1)]
    }

    func currentQuizChIdx() -> Int {
        if wrongAll {
            let pool = wrongAllPool()
            if pool.isEmpty { return qCh }
            return pool[min(max(wrongAllPos, 0), pool.count - 1)].0
        }
        return qCh
    }

    func currentQuizQ() -> QuizQ? {
        let c = currentQuizChIdx()
        guard c >= 0 && c < chapters.count else { return nil }
        let ch = chapters[c]
        let i = currentQuizOrigIdx()
        guard i >= 0 && i < ch.questions.count else { return nil }
        return ch.questions[i]
    }

    func currentQuizKey() -> String {
        "\(currentQuizChIdx())|\(currentQuizOrigIdx())"
    }

    func quizScopeSummary() -> String {
        let title = wrongAll ? "全部错题" : ((qCh >= 0 && qCh < chapters.count) ? chapters[qCh].title : "")
        return title + " · " + quizTypeTextOf(quizTypeFilter)
    }

    func quizFilterSummary() -> String {
        var parts: [String] = []
        if wrongAll { parts.append("全部错题") } else if wrongOnly { parts.append("只看错题") }
        if favOnly { parts.append("只看收藏") }
        if plainUndone {
            parts.append("只练未做")
            if quizAutoRemoveDone { parts.append("答完移除") }
        }
        return parts.joined(separator: " · ")
    }

    func syncedWrongPos() {
        let pool = wrongAllPool()
        if pool.isEmpty { return }
        let p = min(max(wrongAllPos, 0), pool.count - 1)
        wrongAllPos = p
        qCh = pool[p].0
        qIdx = pool[p].1
    }

    func clearQuizAnswerState() {
        picked = []
        submitted = false
        quizExplain = ""
        wrongCompareMatches = []
        wrongComparePos = 0
        wrongCompareShowCard = false
        showQuizNoteEditor = false
        showQuizCorrectionEditor = false
        quizCorrectionTip = ""
    }

    func selectQuizChapter(_ idx: Int) {
        if idx < 0 || idx >= chapters.count { return }
        let wasWrongAll = wrongAll
        showChapterPicker = false
        wrongAll = false
        if wasWrongAll { wrongOnly = false }
        qCh = idx
        qIdx = 0
        clearHold()
        clearQuizAnswerState()
        showSummary = false
        showStats = false
        saveProgress()
        saveV10Settings()
    }

    func setQuizTypeFilter(_ kind: String) {
        if quizTypeFilter == kind { return }
        quizTypeFilter = kind
        clearHold()
        clearQuizAnswerState()
        if wrongAll {
            wrongAllPos = 0
            if !wrongAllPool().isEmpty { syncedWrongPos() }
        } else {
            qIdx = 0
        }
        saveV10Settings()
        if quizPoolSize() > 0 { saveProgress() }
    }

    func setQuizSource(_ kind: String) {
        switch kind {
        case "全部":
            wrongAll = false; wrongOnly = false; favOnly = false; quizHideDone = false
        case "未做":
            favOnly = false; wrongAll = false; wrongOnly = false; quizHideDone = true
        case "错题":
            favOnly = false; wrongAll = false; wrongOnly = true
        case "收藏":
            favOnly = true
        case "全部错题":
            wrongAll = true; wrongOnly = true; wrongAllPos = 0
        default:
            break
        }
        clearHold()
        clearQuizAnswerState()
        qIdx = 0
        if wrongAll && !wrongAllPool().isEmpty { syncedWrongPos() }
        saveV10Settings()
    }

    func quizSourceSelected(_ kind: String) -> Bool {
        switch kind {
        case "未做": return plainUndone
        case "错题": return wrongOnly && !wrongAll
        case "收藏": return favOnly
        case "全部错题": return wrongAll
        default: return !quizHideDone && !wrongOnly && !wrongAll && !favOnly
        }
    }

    func quizSourceLabel(_ kind: String) -> String {
        switch kind {
        case "未做": return "只练未做"
        case "错题": return "只看错题"
        case "收藏": return "只看收藏"
        case "全部错题": return "全部错题"
        default: return "全部题目"
        }
    }

    func toggleWrongOnly() {
        if favOnly { favOnly = false }
        if wrongAll { wrongAll = false; wrongOnly = false } else { wrongOnly = !wrongOnly }
        clearHold(); clearQuizAnswerState(); qIdx = 0
        saveV10Settings()
    }

    func toggleWrongAll() {
        if favOnly { favOnly = false }
        if wrongAll {
            wrongAll = false; wrongOnly = false
            qIdx = 0
        } else {
            wrongAll = true; wrongOnly = true
            wrongAllPos = 0
            if !wrongAllPool().isEmpty { syncedWrongPos() }
        }
        clearHold(); clearQuizAnswerState()
        saveV10Settings()
    }

    func toggleQuizHideDone() {
        if favOnly { return }
        quizHideDone = !quizHideDone
        clearHold(); clearQuizAnswerState(); qIdx = 0
        saveV10Settings()
    }

    func toggleQuizAutoRemoveDone() {
        quizAutoRemoveDone = !quizAutoRemoveDone
        saveV10Settings()
    }

    func resetQuizFilters() {
        quizTypeFilter = "全部"
        quizHideDone = false
        favOnly = false
        wrongOnly = false
        wrongAll = false
        wrongAllPos = 0
        clearHold()
        clearQuizAnswerState()
        qIdx = 0
        saveV10Settings()
    }

    func toggleFavoriteCurrent() {
        if quizPoolSize() == 0 { return }
        let key = currentQuizKey()
        if quizFavorites.contains(key) {
            quizFavorites = quizFavorites.filter { $0 != key }
        } else {
            quizFavorites.append(key)
        }
        saveV10Settings()
        if favOnly { qIdx = 0; clearQuizAnswerState() }
    }

    func quizJumpItems() -> [QuizJumpItem] {
        if wrongAll {
            return wrongAllPool().enumerated().map { (i, p) in QuizJumpItem(pos: i, ch: p.0, qi: p.1) }
        }
        return quizIndices().enumerated().map { (i, qi) in QuizJumpItem(pos: i, ch: qCh, qi: qi) }
    }

    func quizJumpBg(_ item: QuizJumpItem) -> Color {
        guard let st = wrongObj["\(item.ch)|\(item.qi)"] else { return cardC }
        if st.attempts == 0 { return cardC }
        if st.wrong > 0 && st.rightStreak < 2 { return dangerC }
        if st.rightStreak >= 2 { return greenC }
        return correctBgC
    }

    func quizJumpColor(_ item: QuizJumpItem) -> Color {
        guard let st = wrongObj["\(item.ch)|\(item.qi)"] else { return textC }
        if st.attempts == 0 { return textC }
        if st.wrong > 0 && st.rightStreak < 2 { return .white }
        if st.rightStreak >= 2 { return .white }
        return Color(hex: 0x2F4A1F)
    }

    func jumpToQuizItem(_ item: QuizJumpItem) {
        clearHold()
        if wrongAll {
            wrongAllPos = item.pos
            syncedWrongPos()
        } else {
            qIdx = item.pos
        }
        clearQuizAnswerState()
        showQuizJump = false
        saveProgress()
    }

    func nextQuizQuestion() {
        if wrongAll {
            let pool = wrongAllPool()
            if pool.isEmpty { return }
            wrongAllPos = (wrongAllPos + 1) % pool.count
            syncedWrongPos()
            clearQuizAnswerState()
            saveProgress()
            return
        }
        let pool = quizIndices()
        if pool.isEmpty { return }
        let curOrig = currentQuizOrigIdx()
        if plainUndone && quizAutoRemoveDone {
            clearHold()
            let fresh = quizIndices()
            if fresh.isEmpty { qIdx = 0; clearQuizAnswerState(); return }
            var nextPos = 0
            var found = false
            for i in fresh.indices where fresh[i] > curOrig { nextPos = i; found = true; break }
            if !found { nextPos = 0 }
            qIdx = nextPos
            clearQuizAnswerState()
            saveProgress()
            return
        }
        qIdx = (min(max(qIdx, 0), pool.count - 1) + 1) % pool.count
        clearQuizAnswerState()
        saveProgress()
    }

    func prevQuizQuestion() {
        if wrongAll {
            let pool = wrongAllPool()
            if pool.isEmpty { return }
            wrongAllPos = (wrongAllPos - 1 + pool.count) % pool.count
            syncedWrongPos()
            clearQuizAnswerState()
            saveProgress()
            return
        }
        let pool = quizIndices()
        if pool.isEmpty { return }
        let curOrig = currentQuizOrigIdx()
        if plainUndone && quizAutoRemoveDone {
            clearHold()
            let fresh = quizIndices()
            if fresh.isEmpty { qIdx = 0; clearQuizAnswerState(); return }
            var prevPos = fresh.count - 1
            var found = false
            for i in stride(from: fresh.count - 1, through: 0, by: -1) where fresh[i] < curOrig { prevPos = i; found = true; break }
            if !found { prevPos = fresh.count - 1 }
            qIdx = prevPos
            clearQuizAnswerState()
            saveProgress()
            return
        }
        qIdx = (min(max(qIdx, 0), pool.count - 1) - 1 + pool.count) % pool.count
        clearQuizAnswerState()
        saveProgress()
    }

    func isMultiQuiz(_ q: QuizQ) -> Bool {
        q.options.count != 2 && q.answer.split(separator: ",").filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }.count > 1
    }

    func quizOptionLetter(_ q: QuizQ, _ oi: Int, _ opt: String) -> String {
        if oi < 2 && q.options.count == 2 { return opt }
        return String(UnicodeScalar(65 + oi) ?? UnicodeScalar(65)!)
    }

    func toggleQuizPick(_ letter: String) {
        if submitted { return }
        guard let q = currentQuizQ() else { return }
        if isMultiQuiz(q) {
            if picked.contains(letter) { picked = picked.filter { $0 != letter } } else { picked.append(letter) }
        } else {
            picked = [letter]
        }
    }

    func quizPickedText() -> String {
        guard let q = currentQuizQ() else { return "" }
        if q.options.count == 2 { return picked.joined(separator: ",") }
        return picked.sorted().joined(separator: ",")
    }

    func quizAnswerText() -> String {
        guard let q = currentQuizQ() else { return "" }
        if q.options.count == 2 { return q.answer }
        let letters = q.answer.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        var parts: [String] = []
        for l in letters {
            guard let ch = l.first, let ascii = ch.asciiValue else { continue }
            let li = Int(ascii) - 65
            if li >= 0 && li < q.options.count { parts.append(l + "." + q.options[li]) }
        }
        return parts.joined(separator: "；")
    }

    func submitQuiz() {
        if submitted || picked.isEmpty { return }
        let ch = currentQuizChIdx()
        let qi = currentQuizOrigIdx()
        guard let q = currentQuizQ() else { return }
        let answeredKey = "\(ch)|\(qi)"
        let keepUndone = plainUndone
        let oldPool = quizIndices()
        let ok = isOk(q, picked)
        let base = quizExplanation(ch: ch, q: q)
        let quick = quickLinkedTips(q)
        quizExplain = quick.isEmpty ? base : (base + " 【快快记】" + quick)
        submitted = true
        if keepUndone {
            quizHoldPool = oldPool
            quizHoldChapter = qCh
            quizHoldType = quizTypeFilter
        }
        record(ch: ch, qi: qi, ok: ok)
        if !ok { boostLinked(q.stem + " " + quizCorrectAnswerTexts(q).joined(separator: " ")) }
        if wrongAll {
            let pool = wrongAllPool()
            if pool.isEmpty {
                wrongAll = false; wrongOnly = false
            } else {
                if let idx = pool.firstIndex(where: { $0.0 == ch && $0.1 == qi }) {
                    wrongAllPos = idx
                } else {
                    wrongAllPos = min(max(wrongAllPos, 0), pool.count - 1)
                }
                syncedWrongPos()
            }
        }
        if currentQuizKey() != answeredKey {
            clearQuizAnswerState()
        } else {
            wrongCompareMatches = ok ? [] : findWrongCompareMatches(q)
            wrongComparePos = 0
            wrongCompareShowCard = false
        }
        saveProgress()
        recordStudy()
    }

    func statTotals() -> StatTotals {
        var attempts = 0; var correct = 0; var today = 0; var best = 0
        let t = todayStr()
        for (_, st) in wrongObj {
            attempts += st.attempts
            correct += st.correct
            if st.todayDate == t { today += st.todayCount }
            if st.rightStreak > best { best = st.rightStreak }
        }
        return StatTotals(attempts: attempts, correct: correct, today: today, streakBest: best)
    }

    func weakChapterRank() -> String {
        var bestCh = -1; var bestWrong = 0
        for (c, ch) in chapters.enumerated() {
            var n = 0
            for i in ch.questions.indices {
                if let st = wrongObj["\(c)|\(i)"], st.wrong > 0, st.rightStreak < 2 { n += 1 }
            }
            if n > bestWrong { bestWrong = n; bestCh = c }
        }
        return bestCh < 0 ? "暂无明显薄弱章节" : chapters[bestCh].title + "（待练错题 \(bestWrong)）"
    }

    // MARK: 笔记 / 纠错
    func openCurrentQuizNote() {
        quizNoteDraft = quizNotes[currentQuizKey()] ?? ""
        showQuizNoteEditor = true
        showQuizCorrectionEditor = false
    }

    func saveCurrentQuizNote() {
        let key = currentQuizKey()
        let text = quizNoteDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        var m = quizNotes
        if text.isEmpty { m.removeValue(forKey: key) } else { m[key] = text }
        quizNotes = m
        showQuizNoteEditor = false
        saveV10Settings()
    }

    func openCurrentQuizCorrection() {
        if let rec = quizCorrections[currentQuizKey()] {
            let parts = rec.components(separatedBy: "\u{0001}")
            quizCorrectionCategory = parts.first?.isEmpty == false ? parts[0] : "题干有误"
            quizCorrectionNote = parts.count > 1 ? parts[1] : ""
        } else {
            quizCorrectionCategory = "题干有误"
            quizCorrectionNote = ""
        }
        quizCorrectionTip = ""
        showQuizCorrectionEditor = true
        showQuizNoteEditor = false
    }

    func saveCurrentQuizCorrection() {
        if quizCorrectionCategory.isEmpty { quizCorrectionTip = "请选择纠错分类"; return }
        if quizCorrectionCategory == "其他" && quizCorrectionNote.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            quizCorrectionTip = "分类为“其他”时，请填写补充说明"
            return
        }
        var m = quizCorrections
        m[currentQuizKey()] = quizCorrectionCategory + "\u{0001}" + quizCorrectionNote.trimmingCharacters(in: .whitespacesAndNewlines)
        quizCorrections = m
        showQuizCorrectionEditor = false
        quizCorrectionTip = ""
        saveV10Settings()
    }

    func deleteCurrentQuizCorrection() {
        var m = quizCorrections
        m.removeValue(forKey: currentQuizKey())
        quizCorrections = m
        quizCorrectionNote = ""
        quizCorrectionTip = "纠错记录已删除"
        showQuizCorrectionEditor = false
        saveV10Settings()
    }

    func quizCorrectionText(_ rec: String?) -> String {
        guard let rec = rec else { return "" }
        let parts = rec.components(separatedBy: "\u{0001}")
        let cat = parts.first ?? ""
        let note = parts.count > 1 ? parts[1] : ""
        return note.isEmpty ? cat : cat + "（" + note + "）"
    }

    // MARK: 模拟考试
    func examPool() -> [(Int, Int)] {
        var out: [(Int, Int)] = []
        let scope = examScopeIdxs.filter { $0 >= 0 && $0 < chapters.count }
        let chs = scope.isEmpty ? Array(chapters.indices) : scope
        for c in chs {
            for (i, q) in chapters[c].questions.enumerated() {
                if !examTypes.isEmpty && !examTypes.contains(quizTypeKeyOf(q)) { continue }
                let key = "\(c)|\(i)"
                let st = wrongObj[key]
                if examSource == "收藏" {
                    if !quizFavorites.contains(key) { continue }
                } else if examSource == "未做" {
                    if let st = st, st.attempts > 0 { continue }
                } else if examSource == "错题" {
                    if !(st != nil && (st?.wrong ?? 0) > 0 && (st?.rightStreak ?? 0) < 2) { continue }
                }
                out.append((c, i))
            }
        }
        return out
    }

    func examScopeTitle() -> String {
        let valid = examScopeIdxs.filter { $0 >= 0 && $0 < chapters.count }
        if valid.isEmpty { return "全卷" }
        if valid.count == 1 { return chapters[valid[0]].title }
        return "已选 \(valid.count) 章"
    }

    func examScopeSummary() -> String {
        let valid = examScopeIdxs.filter { $0 >= 0 && $0 < chapters.count }.count
        let n = examPool().count
        return valid == 0 ? "全卷 · \(n) 题" : "已选 \(valid) 章 · \(n) 题"
    }

    func examSaveCurrent() {
        var m = examAnswers
        m[examPos] = examPicked.sorted()
        examAnswers = m
    }

    func examAnswered(_ p: Int) -> Bool {
        if p == examPos { return !examPicked.isEmpty }
        return !(examAnswers[p] ?? []).isEmpty
    }

    func examAnsweredCount() -> Int {
        examChL.indices.filter { examAnswered($0) }.count
    }

    func examLoadPos(_ pos: Int) {
        examPicked = examAnswers[pos] ?? []
    }

    func examCurQ() -> QuizQ? {
        guard examPos >= 0 && examPos < examChL.count && examPos < examQiL.count else { return nil }
        let c = examChL[examPos]
        let i = examQiL[examPos]
        guard c >= 0 && c < chapters.count else { return nil }
        let qs = chapters[c].questions
        guard i >= 0 && i < qs.count else { return nil }
        return qs[i]
    }

    func examIsMulti() -> Bool {
        guard let q = examCurQ() else { return false }
        return isMultiQuiz(q)
    }

    func examIsCorrectAt(_ p: Int) -> Bool {
        guard p >= 0 && p < examChL.count && p < examQiL.count else { return false }
        let c = examChL[p]
        let i = examQiL[p]
        guard c >= 0 && c < chapters.count else { return false }
        let qs = chapters[c].questions
        guard i >= 0 && i < qs.count else { return false }
        let pk = p == examPos ? examPicked : (examAnswers[p] ?? [])
        return isOk(qs[i], pk)
    }

    func examScore() -> ExamScore {
        var right = 0
        let total = examChL.count
        for p in 0..<total where examIsCorrectAt(p) { right += 1 }
        return ExamScore(right: right, total: total, pct: total > 0 ? Int((Double(right) * 100.0 / Double(total)).rounded()) : 0)
    }

    func examChapterStats() -> String {
        var seenOrder: [Int] = []
        var seen: [Int: [Int]] = [:]
        for p in 0..<examChL.count {
            let c = examChL[p]
            if seen[c] == nil { seen[c] = [0, 0]; seenOrder.append(c) }
            seen[c]![1] += 1
            if examIsCorrectAt(p) { seen[c]![0] += 1 }
        }
        return seenOrder.map { c in
            let arr = seen[c] ?? [0, 0]
            return ((c >= 0 && c < chapters.count) ? chapters[c].title : "") + "：\(arr[0])/\(arr[1])"
        }.joined(separator: "；")
    }

    func examTypeStats() -> String {
        let order = ["A", "B", "D", "X", "判断", "其他"]
        var seen: [String: [Int]] = [:]
        for p in 0..<examChL.count {
            let c = examChL[p]; let i = examQiL[p]
            guard c >= 0 && c < chapters.count, i >= 0 && i < chapters[c].questions.count else { continue }
            let k0 = quizTypeKeyOf(chapters[c].questions[i])
            let k = k0.isEmpty ? "其他" : k0
            if seen[k] == nil { seen[k] = [0, 0] }
            seen[k]![1] += 1
            if examIsCorrectAt(p) { seen[k]![0] += 1 }
        }
        var parts: [String] = []
        for k in order {
            guard let arr = seen[k] else { continue }
            let label = k == "其他" ? "其他题型" : quizTypeTextOf(k)
            parts.append(label + " \(arr[0])/\(arr[1])")
        }
        return parts.isEmpty ? "暂无" : parts.joined(separator: "｜")
    }

    func startExam() {
        let pool = examPool()
        if pool.isEmpty {
            examSetupTip = "当前范围/题型/来源没有可用题目，请调整筛选"
            return
        }
        examSetupTip = ""
        let order = shuffleArr(Array(pool.indices))
        var want = Int(examCount.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 30
        if want <= 0 { want = 30 }
        want = min(want, pool.count)
        examChL = (0..<want).map { pool[order[$0]].0 }
        examQiL = (0..<want).map { pool[order[$0]].1 }
        examAnswers = [:]
        examPos = 0
        examPicked = []
        examMarked = []
        showExamCard = false
        showExamConfirm = false
        var mins = Int(examTimeMin.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 30
        if mins <= 0 { mins = 30 }
        examLeft = mins * 60
        examGraded = false
        examMode = 2
        startExamTimer()
    }

    func startExamTimer() {
        examTimer?.invalidate()
        examTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let s = self else { return }
            if s.examMode == 2 {
                s.examLeft -= 1
                if s.examLeft <= 0 { s.finishExamUi() }
            } else {
                s.examTimer?.invalidate()
                s.examTimer = nil
            }
        }
    }

    func finishExamUi() {
        if examMode != 2 { return }
        examSaveCurrent()
        finishExam()
        examMode = 3
        examTimer?.invalidate()
        examTimer = nil
    }

    func requestExamFinish() {
        examSaveCurrent()
        if examChL.count - examAnsweredCount() > 0 {
            showExamConfirm = true
        } else {
            finishExamUi()
        }
    }

    // MARK: 解析生成（quizCardBrief / quizExplanation / 快快记联动）
    func trimEndPunct(_ s: String) -> String {
        var t = s
        while let last = t.last, "。；;，,".contains(last) { t.removeLast() }
        return t.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func quizCardBrief(_ c: Card) -> String {
        let ans = c.answer.trimmingCharacters(in: .whitespacesAndNewlines)
        if c.deck == "中药总论" {
            var t = ans.replacingOccurrences(of: "•", with: " ").replacingOccurrences(of: "·", with: " ")
                .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if let d = t.range(of: "。") {
                let pos = t.distance(from: t.startIndex, to: d.lowerBound)
                if pos > 0 && pos < 90 { t = String(t[..<d.lowerBound]) }
            }
            if t.count > 100 { t = String(t.prefix(100)).trimmingCharacters(in: .whitespacesAndNewlines) + "…" }
            return trimEndPunct(t)
        }
        var head = "【功效】"
        var st = ans.range(of: head)
        if st == nil { head = "【主治】"; st = ans.range(of: head) }
        if let r = st {
            var seg = String(ans[r.upperBound...])
            if let nl = seg.range(of: "\n") { seg = String(seg[..<nl.lowerBound]) }
            if let nx = seg.range(of: "【") { seg = String(seg[..<nx.lowerBound]) }
            seg = seg.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            seg = trimEndPunct(seg)
            if seg.count >= 2 { return seg }
        }
        var first = ans
        if let nl2 = first.range(of: "\n") { first = String(first[..<nl2.lowerBound]) }
        first = first.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if let d2 = first.range(of: "。") {
            let pos = first.distance(from: first.startIndex, to: d2.lowerBound)
            if pos > 0 { first = String(first[..<d2.lowerBound]) }
        }
        first = first.replacingOccurrences(of: "^.*?(功效为|功效：|功能主治为|功能：|主治为)", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        first = first.replacingOccurrences(of: "^[（(][^）)]*[）)]", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return trimEndPunct(first)
    }

    func quizBestHerbCard(_ tag: String) -> Card? {
        var best: Card? = nil
        var bestScore = -1
        var bestLen = -1
        for c in cards {
            if c.tag.trimmingCharacters(in: .whitespacesAndNewlines) != tag || c.deck == "中药总论" { continue }
            let ans = c.answer
            let score = ans.contains("【功效】") ? 2 : (ans.contains("功效") ? 1 : 0)
            let ef = quizCardBrief(c)
            if ef.count >= 2 && (score > bestScore || (score == bestScore && ef.count > bestLen)) {
                best = c; bestScore = score; bestLen = ef.count
            }
        }
        return best
    }

    func quizBestGeneralCard(_ tag: String) -> Card? {
        var best: Card? = nil
        var bestLen = -1
        for c in cards {
            if c.tag.trimmingCharacters(in: .whitespacesAndNewlines) != tag || c.deck != "中药总论" { continue }
            let ef = quizCardBrief(c)
            if ef.count > bestLen { best = c; bestLen = ef.count }
        }
        return best
    }

    func quizClamp(_ text: String) -> String {
        var t = text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if t.count > 150 { t = String(t.prefix(150)).trimmingCharacters(in: .whitespacesAndNewlines) + "…" }
        return t
    }

    func quizSummarySnippet(_ ch: Int, _ ansTexts: [String]) -> String {
        let summary = (ch >= 0 && ch < chapters.count) ? chapters[ch].summary : ""
        let s = summary.replacingOccurrences(of: "[内容提要]", with: "")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if s.count < 4 { return "" }
        for a in ansTexts {
            if a == "正确" || a == "错误" { continue }
            let key = a.filter { !$0.isWhitespace && !"《》“”\"'‘’（）()".contains($0) }.trimmingCharacters(in: .whitespacesAndNewlines)
            if key.count < 2 { continue }
            guard let r = s.range(of: key) else { continue }
            let idx = s.distance(from: s.startIndex, to: r.lowerBound)
            var start = max(idx - 24, 0)
            if start > 0 {
                let from = s.index(s.startIndex, offsetBy: start)
                if let sp = s.range(of: " ", range: from..<r.lowerBound) {
                    start = s.distance(from: s.startIndex, to: sp.upperBound)
                }
            }
            var end = min(idx + key.count + 60, s.count)
            let si = s.index(s.startIndex, offsetBy: start)
            let ei = s.index(s.startIndex, offsetBy: end)
            var snip = String(s[si..<ei]).trimmingCharacters(in: .whitespacesAndNewlines)
            if snip.count > 115 { snip = String(snip.prefix(115)).trimmingCharacters(in: .whitespacesAndNewlines) + "…" }
            return "教材提要：" + snip + (end < s.count ? "…" : "")
        }
        return ""
    }

    func quizExplanation(ch: Int, q: QuizQ) -> String {
        do {
            let ansTexts = quizCorrectAnswerTexts(q)
            let ansJoined = ansTexts.joined(separator: " ")
            let stem = q.stem
            var lines: [String] = []
            var ansTags: [String] = []
            for c in cards where c.deck != "中药总论" {
                let nm = c.tag.trimmingCharacters(in: .whitespacesAndNewlines)
                if nm.count >= 2 && ansJoined.contains(nm) && !ansTags.contains(nm) { ansTags.append(nm) }
            }
            ansTags.sort { $0.count > $1.count }
            var chosen: [String] = []
            for nm in ansTags {
                if lines.count >= 2 { break }
                if chosen.contains(where: { $0.contains(nm) }) { continue }
                if let c = quizBestHerbCard(nm) {
                    let ef = quizCardBrief(c)
                    if ef.count >= 2 { lines.append(nm + "：" + ef + "。"); chosen.append(nm) }
                }
            }
            if !lines.isEmpty { return quizClamp(lines.joined(separator: " ")) }
            var stemName = ""
            var stemPos = 1000000
            var stemLen = 0
            for c in cards where c.deck != "中药总论" {
                let nm = c.tag.trimmingCharacters(in: .whitespacesAndNewlines)
                if nm.count < 2 { continue }
                if let r = stem.range(of: nm) {
                    let pos = stem.distance(from: stem.startIndex, to: r.lowerBound)
                    if pos < stemPos || (pos == stemPos && nm.count > stemLen) {
                        stemName = nm; stemPos = pos; stemLen = nm.count
                    }
                }
            }
            if stemName.count >= 2, let c = quizBestHerbCard(stemName) {
                let ef = quizCardBrief(c)
                if ef.count >= 2 { return quizClamp(stemName + "：" + ef + "。") }
            }
            var seenTheory: [String] = []
            for c in cards where c.deck == "中药总论" {
                if lines.count >= 2 { break }
                let nm = c.tag.trimmingCharacters(in: .whitespacesAndNewlines)
                if nm.count < 2 || seenTheory.contains(nm) { continue }
                if stem.contains(nm) || ansJoined.contains(nm) {
                    let ef = quizCardBrief(c)
                    if ef.count >= 2 { seenTheory.append(nm); lines.append(nm + "：" + ef + "。") }
                }
            }
            if lines.isEmpty && stem.contains("中药") && ansJoined.contains("中医理论") {
                if let c3 = quizBestGeneralCard("中药概念") {
                    let ef = quizCardBrief(c3)
                    if ef.count >= 2 { lines.append("中药概念：" + ef + "。") }
                }
            }
            if !lines.isEmpty { return quizClamp(lines.joined(separator: " ")) }
            let snip = quizSummarySnippet(ch, ansTexts)
            if !snip.isEmpty { return quizClamp(snip) }
            return "答案是" + ansTexts.joined(separator: "、") + "，请对照本章提要和教材相关内容复习。"
        } catch {
            return ""
        }
    }

    // MARK: 快快记联动
    func findQuick(_ name: String) -> (Int, QuickGroup?) {
        let nm = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if nm.count < 2 { return (-1, nil) }
        for (ci, ch) in quickChapters.enumerated() {
            for g in ch.groups {
                for pr in g.paragraphs where pr.kind == "herb" {
                    let h = herbNameOf(pr.text)
                    if h == nm { return (ci, g) }
                }
            }
        }
        for (ci, ch) in quickChapters.enumerated() {
            for g in ch.groups {
                for pr in g.paragraphs where pr.kind == "herb" {
                    let h = herbNameOf(pr.text)
                    if h.count >= 2 && (h.contains(nm) || nm.contains(h)) { return (ci, g) }
                }
            }
        }
        return (-1, nil)
    }

    func herbNameOf(_ text: String) -> String {
        var t = text
        if let r = t.range(of: "：") { t = String(t[..<r.lowerBound]) }
        if let r = t.range(of: ":") { t = String(t[..<r.lowerBound]) }
        return t.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func quickTipsFor(_ name: String) -> [String] {
        guard let g = findQuick(name).1 else { return [] }
        return g.paragraphs.filter { $0.kind == "tip" }.map { $0.text }
    }

    func quickLinkedTips(_ q: QuizQ) -> String {
        var names: [String] = []
        for c in cards {
            let nm = c.tag.trimmingCharacters(in: .whitespacesAndNewlines)
            if nm.count >= 2 && q.stem.contains(nm) && !names.contains(nm) { names.append(nm) }
        }
        for ch in quickChapters {
            for g in ch.groups {
                for pr in g.paragraphs where pr.kind == "herb" {
                    let h = herbNameOf(pr.text)
                    if h.count >= 2 && names.contains(h) {
                        let tips = g.paragraphs.filter { $0.kind == "tip" }.map { $0.text }
                        if !tips.isEmpty {
                            var o = "【" + g.label + "】" + tips.joined(separator: " ")
                            if o.count > 180 { o = String(o.prefix(180)).trimmingCharacters(in: .whitespacesAndNewlines) + "…" }
                            return o
                        }
                    }
                }
            }
        }
        return ""
    }
}
