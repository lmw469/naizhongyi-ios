import Foundation

func plainCompareName(_ raw: String) -> String {
    var t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
    if let r = t.range(of: "（") { t = String(t[..<r.lowerBound]) }
    if let r = t.range(of: "(") { t = String(t[..<r.lowerBound]) }
    return t.trimmingCharacters(in: .whitespacesAndNewlines)
}

/// 正确答案对应的选项文本
func quizCorrectAnswerTexts(_ q: QuizQ) -> [String] {
    if q.options.count == 2 { return [q.answer] }
    var out: [String] = []
    let letters = q.answer.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
    for l in letters {
        guard let ch = l.first, let ascii = ch.asciiValue else { continue }
        let li = Int(ascii) - 65
        if li >= 0 && li < q.options.count {
            out.append(q.options[li].trimmingCharacters(in: .whitespacesAndNewlines))
        }
    }
    return out
}

func shuffleArr<T>(_ src: [T]) -> [T] {
    var a = src
    if a.count > 1 {
        for i in stride(from: a.count - 1, through: 1, by: -1) {
            let j = Int.random(in: 0...i)
            a.swapAt(i, j)
        }
    }
    return a
}

extension AppStore {
    func isAcupointCmp(_ c: Cmp) -> Bool {
        c.leftDeck.contains("经") || c.leftDeck.contains("脉")
    }
    var acupointCompareList: [Cmp] { compare.filter { isAcupointCmp($0) } }
    var herbCompareList: [Cmp] { compare.filter { !isAcupointCmp($0) } }
    var currentComparePairs: [Cmp] { compareCategory == 1 ? herbCompareList : acupointCompareList }
    var currentComparePair: Cmp? {
        let l = currentComparePairs
        if compareIndex < 0 || compareIndex >= l.count { return nil }
        return l[compareIndex]
    }

    func setCompareIndex(_ v: Int) {
        let len = currentComparePairs.count
        if len == 0 { compareIndex = 0 } else { compareIndex = ((v % len) + len) % len }
    }

    func switchCompareCategory(_ cat: Int) {
        if cat == compareCategory { return }
        closeCompareQuiz()
        compareCategory = cat
        compareIndex = 0
    }

    func findWrongCompareMatches(_ q: QuizQ) -> [Int] {
        var out: [Int] = []
        if compare.isEmpty { return out }
        let hay = q.stem + " " + quizCorrectAnswerTexts(q).joined(separator: " ")
        for (i, pair) in compare.enumerated() {
            let ln = plainCompareName(pair.leftName)
            let rn = plainCompareName(pair.rightName)
            if (ln.count >= 2 && hay.contains(ln)) || (rn.count >= 2 && hay.contains(rn)) {
                out.append(i)
            }
        }
        return out
    }

    func compareShortName(_ idx: Int) -> String {
        guard idx >= 0 && idx < compare.count else { return "" }
        let p = compare[idx]
        return plainCompareName(p.leftName) + " vs " + plainCompareName(p.rightName)
    }

    var currentWrongCompareIndex: Int {
        if wrongComparePos < 0 || wrongComparePos >= wrongCompareMatches.count { return -1 }
        return wrongCompareMatches[wrongComparePos]
    }

    func syncCompareFromGlobal(_ gi: Int) {
        if gi < 0 || gi >= compare.count { return }
        let aLen = acupointCompareList.count
        let isHerb = gi >= aLen
        let local = isHerb ? gi - aLen : gi
        compareCategory = isHerb ? 1 : 0
        compareIndex = local
    }

    func buildCompareQuizFor(isHerb: Bool, pairIndex: Int) -> [CompareQuizQuestion] {
        var qs: [CompareQuizQuestion] = []
        let list = isHerb ? herbCompareList : acupointCompareList
        if pairIndex < 0 || pairIndex >= list.count { return qs }
        let pair = list[pairIndex]
        let lp = plainCompareName(pair.leftName)
        let rp = plainCompareName(pair.rightName)
        let leftPlain = lp.isEmpty ? pair.leftName : lp
        let rightPlain = rp.isEmpty ? pair.rightName : rp
        let locKind = isHerb ? "性味归经" : "定位"
        let specKind = isHerb ? "功效与配伍特点" : "特定穴/属性"

        func makeQ(_ prompt: String, _ correct: String, _ counterpart: String, _ pool: [String]) -> CompareQuizQuestion? {
            let corr = correct.trimmingCharacters(in: .whitespacesAndNewlines)
            if corr.isEmpty { return nil }
            var picked: [String] = []
            var seen: [String] = [corr]
            let cp = counterpart.trimmingCharacters(in: .whitespacesAndNewlines)
            if !cp.isEmpty && !seen.contains(cp) { seen.append(cp); picked.append(cp) }
            for v0 in shuffleArr(pool) {
                if picked.count >= 3 { break }
                let v = v0.trimmingCharacters(in: .whitespacesAndNewlines)
                if v.isEmpty || seen.contains(v) { continue }
                seen.append(v)
                picked.append(v)
            }
            return CompareQuizQuestion(prompt: prompt, options: shuffleArr([corr] + picked), correct: corr)
        }

        func fieldPool(_ getter: (Cmp) -> String) -> [String] {
            var pool: [String] = []
            for (i, p) in list.enumerated() where i != pairIndex {
                let v = getter(p)
                if !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !pool.contains(v) { pool.append(v) }
            }
            return pool
        }

        func addQ(_ q: CompareQuizQuestion?) { if let q = q { qs.append(q) } }
        addQ(makeQ(leftPlain + "的" + locKind + "是哪一项？", pair.leftLoc, pair.rightLoc, fieldPool { $0.leftLoc }))
        addQ(makeQ(rightPlain + "的" + locKind + "是哪一项？", pair.rightLoc, pair.leftLoc, fieldPool { $0.rightLoc }))
        addQ(makeQ(leftPlain + "的" + specKind + "是哪一项？", pair.leftSpec, pair.rightSpec, fieldPool { $0.leftSpec }))
        addQ(makeQ(rightPlain + "的" + specKind + "是哪一项？", pair.rightSpec, pair.leftSpec, fieldPool { $0.rightSpec }))
        addQ(makeQ(leftPlain + "与" + rightPlain + "的关键区别是哪一项？", pair.keyDiff, "", fieldPool { $0.keyDiff }))
        return shuffleArr(qs)
    }

    func openCompareQuizInCat(isHerb: Bool, pairIndex: Int, fromWrong: Bool) {
        let list = isHerb ? herbCompareList : acupointCompareList
        if pairIndex < 0 || pairIndex >= list.count { return }
        compareQuizIsHerb = isHerb
        compareQuizPairIdx = pairIndex
        compareQuizFromWrong = fromWrong
        let qs = buildCompareQuizFor(isHerb: isHerb, pairIndex: pairIndex)
        compareQuizQs = qs
        if qs.isEmpty { return }
        compareQuizQIdx = 0
        compareQuizPicked = ""
        compareQuizScore = 0
        compareQuizFinished = false
        compareQuizShow = true
    }

    func openCompareQuizGlobal(_ gi: Int, fromWrong: Bool) {
        if gi < 0 || gi >= compare.count { return }
        syncCompareFromGlobal(gi)
        let aLen = acupointCompareList.count
        let isHerb = gi >= aLen
        let local = isHerb ? gi - aLen : gi
        openCompareQuizInCat(isHerb: isHerb, pairIndex: local, fromWrong: fromWrong)
    }

    func closeCompareQuiz() {
        compareQuizShow = false
        compareQuizPicked = ""
        compareQuizFinished = false
    }

    func answerCompareQuiz(_ opt: String) {
        if !compareQuizPicked.isEmpty || compareQuizFinished { return }
        if compareQuizQIdx < 0 || compareQuizQIdx >= compareQuizQs.count { return }
        let q = compareQuizQs[compareQuizQIdx]
        compareQuizPicked = opt
        if opt == q.correct { compareQuizScore += 1 }
    }

    func nextCompareQuiz() {
        if compareQuizPicked.isEmpty { return }
        if compareQuizQIdx >= compareQuizQs.count - 1 {
            compareQuizFinished = true
            compareQuizPicked = "__done__"
        } else {
            compareQuizQIdx += 1
            compareQuizPicked = ""
        }
    }

    func restartCompareQuiz() {
        openCompareQuizInCat(isHerb: compareQuizIsHerb, pairIndex: compareQuizPairIdx, fromWrong: compareQuizFromWrong)
    }

    var currentQuizPair: Cmp? {
        let list = compareQuizIsHerb ? herbCompareList : acupointCompareList
        if compareQuizPairIdx < 0 || compareQuizPairIdx >= list.count { return nil }
        return list[compareQuizPairIdx]
    }
}
