import Foundation

func fmtDays(_ d: Double) -> String {
    if d == Double(Int(d)) { return String(Int(d)) }
    return String(d)
}

extension AppStore {
    func dueCardsFor() -> [Card] {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        return cards.filter { c in
            if dueDeck == "今日所学" { return todayLearned.contains(c.id) }
            return (dueDeck == "全部" || c.deck == dueDeck) && (!reviewOnlyKey || c.isKey) && (c.next == 0 || c.next <= now)
        }
    }

    var selectableDecks: [String] {
        var seen: [String] = []
        for c in cards where !seen.contains(c.deck) { seen.append(c.deck) }
        return seen
    }

    func quizPoolCards() -> [Card] {
        cards.filter { selDecks.contains($0.deck) && (!quizOnlyKey || $0.isKey) }
    }

    func quizRangeSummary() -> String {
        let all = selectableDecks
        if selDecks.isEmpty { return "未选牌组" }
        if selDecks.count == all.count { return "全部牌组" }
        if selDecks.count == 1 { return selDecks[0] }
        return selDecks[0] + " 等 \(selDecks.count) 个牌组"
    }

    func startRandomQuiz() {
        let pool = quizPoolCards()
        if pool.isEmpty {
            quizTip = "当前筛选下没有卡片，请调整范围。"
            return
        }
        let shuffled = pool.shuffled()
        let n = Int(quizCountN) ?? shuffled.count
        let fc = n > 0 ? min(n, shuffled.count) : shuffled.count
        quizCards = Array(shuffled.prefix(fc))
        quizPos = 0
        quizFlip = false
        quizTip = ""
        quizRunning = true
    }

    func markLearnedToday(_ id: String) {
        if !todayLearned.contains(id) {
            todayLearned.append(id)
            defaults.set(todayLearned.joined(separator: ","), forKey: "todaylearned")
        }
    }
}
