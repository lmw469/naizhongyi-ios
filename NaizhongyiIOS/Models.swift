import Foundation

struct Card: Codable, Identifiable, Equatable {
    var id: String
    var deck: String
    var tag: String
    var question: String
    var answer: String
    var needling: String
    var isKey: Bool
    var level: Int
    var next: Int64

    enum CodingKeys: String, CodingKey { case id, deck, tag, question, answer, needling, isKey, level, next }

    init(id: String, deck: String, tag: String, question: String, answer: String, needling: String, isKey: Bool, level: Int, next: Int64) {
        self.id = id; self.deck = deck; self.tag = tag; self.question = question; self.answer = answer
        self.needling = needling; self.isKey = isKey; self.level = level; self.next = next
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? ""
        deck = (try? c.decode(String.self, forKey: .deck)) ?? ""
        tag = (try? c.decode(String.self, forKey: .tag)) ?? ""
        question = (try? c.decode(String.self, forKey: .question)) ?? ""
        answer = (try? c.decode(String.self, forKey: .answer)) ?? ""
        needling = (try? c.decode(String.self, forKey: .needling)) ?? ""
        isKey = (try? c.decode(Bool.self, forKey: .isKey)) ?? false
        level = (try? c.decode(Int.self, forKey: .level)) ?? 0
        if let n = try? c.decode(Int64.self, forKey: .next) { next = n } else { next = 0 }
    }
}

struct Cloze: Codable, Identifiable {
    var id: String
    var deck: String
    var title: String
    var sentenceBefore: String
    var sentenceAfter: String
    var correctWord: String
    var options: [String]
    var tip: String

    enum CodingKeys: String, CodingKey { case id, deck, title, sentenceBefore, sentenceAfter, correctWord, options, tip }

    init(id: String, deck: String, title: String, sentenceBefore: String, sentenceAfter: String, correctWord: String, options: [String], tip: String) {
        self.id = id; self.deck = deck; self.title = title; self.sentenceBefore = sentenceBefore; self.sentenceAfter = sentenceAfter
        self.correctWord = correctWord; self.options = options; self.tip = tip
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? ""
        deck = (try? c.decode(String.self, forKey: .deck)) ?? ""
        title = (try? c.decode(String.self, forKey: .title)) ?? ""
        sentenceBefore = (try? c.decode(String.self, forKey: .sentenceBefore)) ?? ""
        sentenceAfter = (try? c.decode(String.self, forKey: .sentenceAfter)) ?? ""
        correctWord = (try? c.decode(String.self, forKey: .correctWord)) ?? ""
        options = (try? c.decode([String].self, forKey: .options)) ?? []
        tip = (try? c.decode(String.self, forKey: .tip)) ?? ""
    }
}

struct Cmp: Codable, Identifiable {
    var id: String
    var category: String
    var leftName: String
    var leftDeck: String
    var leftLoc: String
    var leftSpec: String
    var rightName: String
    var rightDeck: String
    var rightLoc: String
    var rightSpec: String
    var keyDiff: String

    enum CodingKeys: String, CodingKey { case id, category, leftName, leftDeck, leftLoc, leftSpec, rightName, rightDeck, rightLoc, rightSpec, keyDiff }

    init(id: String, category: String, leftName: String, leftDeck: String, leftLoc: String, leftSpec: String, rightName: String, rightDeck: String, rightLoc: String, rightSpec: String, keyDiff: String) {
        self.id = id; self.category = category
        self.leftName = leftName; self.leftDeck = leftDeck; self.leftLoc = leftLoc; self.leftSpec = leftSpec
        self.rightName = rightName; self.rightDeck = rightDeck; self.rightLoc = rightLoc; self.rightSpec = rightSpec
        self.keyDiff = keyDiff
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = (try? c.decode(String.self, forKey: .id)) ?? ""
        category = (try? c.decode(String.self, forKey: .category)) ?? ""
        leftName = (try? c.decode(String.self, forKey: .leftName)) ?? ""
        leftDeck = (try? c.decode(String.self, forKey: .leftDeck)) ?? ""
        leftLoc = (try? c.decode(String.self, forKey: .leftLoc)) ?? ""
        leftSpec = (try? c.decode(String.self, forKey: .leftSpec)) ?? ""
        rightName = (try? c.decode(String.self, forKey: .rightName)) ?? ""
        rightDeck = (try? c.decode(String.self, forKey: .rightDeck)) ?? ""
        rightLoc = (try? c.decode(String.self, forKey: .rightLoc)) ?? ""
        rightSpec = (try? c.decode(String.self, forKey: .rightSpec)) ?? ""
        keyDiff = (try? c.decode(String.self, forKey: .keyDiff)) ?? ""
    }
}

struct QuizQ: Codable {
    var type: String
    var stem: String
    var options: [String]
    var answer: String

    enum CodingKeys: String, CodingKey { case type, stem, options, answer }

    init(type: String, stem: String, options: [String], answer: String) {
        self.type = type; self.stem = stem; self.options = options; self.answer = answer
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        type = (try? c.decode(String.self, forKey: .type)) ?? ""
        stem = (try? c.decode(String.self, forKey: .stem)) ?? ""
        options = (try? c.decode([String].self, forKey: .options)) ?? []
        answer = (try? c.decode(String.self, forKey: .answer)) ?? ""
    }
}

struct QuizCh: Codable {
    var title: String
    var summary: String
    var questions: [QuizQ]

    enum CodingKeys: String, CodingKey { case title, summary, questions }

    init(title: String, summary: String, questions: [QuizQ]) {
        self.title = title; self.summary = summary; self.questions = questions
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = (try? c.decode(String.self, forKey: .title)) ?? ""
        summary = (try? c.decode(String.self, forKey: .summary)) ?? ""
        questions = (try? c.decode([QuizQ].self, forKey: .questions)) ?? []
    }
}

struct WrongStat: Codable, Equatable {
    var wrong: Int = 0
    var rightStreak: Int = 0
    var attempts: Int = 0
    var correct: Int = 0
    var todayCount: Int = 0
    var todayDate: String = ""
}

struct QuickPara: Codable {
    var kind: String
    var text: String

    enum CodingKeys: String, CodingKey { case kind, text }

    init(kind: String, text: String) { self.kind = kind; self.text = text }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        kind = (try? c.decode(String.self, forKey: .kind)) ?? ""
        text = (try? c.decode(String.self, forKey: .text)) ?? ""
    }
}

struct QuickGroup: Codable {
    var label: String
    var section: String
    var paragraphs: [QuickPara]

    enum CodingKeys: String, CodingKey { case label, section, paragraphs }

    init(label: String, section: String, paragraphs: [QuickPara]) {
        self.label = label; self.section = section; self.paragraphs = paragraphs
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        label = (try? c.decode(String.self, forKey: .label)) ?? ""
        section = (try? c.decode(String.self, forKey: .section)) ?? ""
        paragraphs = (try? c.decode([QuickPara].self, forKey: .paragraphs)) ?? []
    }
}

struct QuickChapter: Codable {
    var title: String
    var intro: String
    var groups: [QuickGroup]

    enum CodingKeys: String, CodingKey { case title, intro, groups }

    init(title: String, intro: String, groups: [QuickGroup]) {
        self.title = title; self.intro = intro; self.groups = groups
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = (try? c.decode(String.self, forKey: .title)) ?? ""
        intro = (try? c.decode(String.self, forKey: .intro)) ?? ""
        groups = (try? c.decode([QuickGroup].self, forKey: .groups)) ?? []
    }
}

struct SLine: Identifiable {
    let id = UUID()
    var kind: String
    var title: String
    var text: String
}

struct CompareQuizQuestion: Identifiable, Equatable {
    let id = UUID()
    var prompt: String
    var options: [String]
    var correct: String
}

struct StatTotals {
    var attempts: Int
    var correct: Int
    var today: Int
    var streakBest: Int
}

struct ExamScore {
    var right: Int
    var total: Int
    var pct: Int
}

func todayStr() -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    return f.string(from: Date())
}

func yesterdayStr() -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    return f.string(from: Date(timeIntervalSinceNow: -86400))
}
