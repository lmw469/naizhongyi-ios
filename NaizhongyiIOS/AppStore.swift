import SwiftUI
import UIKit
import AVFoundation
import UserNotifications

final class AppStore: ObservableObject {
    // MARK: - 数据
    @Published var loaded = false
    @Published var cards: [Card] = []
    @Published var cloze: [Cloze] = []
    @Published var compare: [Cmp] = []
    @Published var chapters: [QuizCh] = []
    @Published var quickChapters: [QuickChapter] = []

    // MARK: - 导航 / 练习
    @Published var tab = 0
    @Published var learnMode = 0
    @Published var qCh = 8
    @Published var qIdx = 0
    @Published var picked: [String] = []
    @Published var submitted = false
    @Published var showSummary = false
    @Published var wrongOnly = false
    @Published var showStats = false
    @Published var wrongAll = false
    @Published var wrongAllPos = 0
    @Published var wrongObj: [String: WrongStat] = [:]
    @Published var clozeIdx = 0
    @Published var clozePick = ""
    @Published var clozeShow = false
    @Published var cmpIdx = 0

    // MARK: - 习题筛选
    @Published var quizTypeFilter = "全部"
    @Published var quizHideDone = false
    @Published var quizAutoRemoveDone = true
    @Published var favOnly = false
    @Published var quizFavorites: [String] = []
    @Published var showQuizSettings = false
    @Published var showAnswerCard = false
    @Published var showChapterPicker = false
    @Published var quizSettingsChapterOpen = false
    @Published var wrongCompareMatches: [Int] = []
    @Published var wrongComparePos = 0
    @Published var wrongCompareShowCard = false
    @Published var quizExplain = ""
    @Published var quizHoldPool: [Int] = []
    @Published var quizHoldChapter = -1
    @Published var quizHoldType = ""
    @Published var showQuizJump = false
    @Published var showQuizMore = false
    @Published var quizNotes: [String: String] = [:]
    @Published var quizCorrections: [String: String] = [:]
    @Published var showQuizNoteEditor = false
    @Published var showQuizCorrectionEditor = false
    @Published var quizNoteDraft = ""
    @Published var quizCorrectionCategory = "题干有误"
    @Published var quizCorrectionNote = ""
    @Published var quizCorrectionTip = ""

    // MARK: - 考试
    @Published var examMode = 0
    @Published var examScope = -1
    @Published var examCount = "30"
    @Published var examTimeMin = "30"
    @Published var examLeft = 0
    @Published var examChL: [Int] = []
    @Published var examQiL: [Int] = []
    @Published var examPos = 0
    @Published var examPicked: [String] = []
    @Published var examAnswers: [Int: [String]] = [:]
    @Published var examGraded = false
    @Published var examScopeIdxs: [Int] = []
    @Published var examTypes: [String] = []
    @Published var examSource = "全部"
    @Published var examSetupTip = ""
    @Published var showExamCard = false
    @Published var examMarked: [Int] = []
    @Published var showExamConfirm = false

    // MARK: - 复习
    @Published var reviewMode = 0
    @Published var dueDeck = "全部"
    @Published var flipped = false
    @Published var reviewOnlyKey = false
    @Published var duePos = 0
    @Published var selDecks: [String] = ["手太阴肺经", "足阳明胃经", "足太阳膀胱经"]
    @Published var quizOnlyKey = false
    @Published var quizCountN = "10"
    @Published var quizRunning = false
    @Published var quizPos = 0
    @Published var quizFlip = false
    @Published var quizTip = ""
    @Published var todayLearned: [String] = []
    @Published var deletedIds: [String] = []
    @Published var showReviewDeckSheet = false
    @Published var showQuizScopeSheet = false
    @Published var showQuizDeckSheet = false

    // MARK: - 药典 / 快快记
    @Published var herbKw = ""
    @Published var herbDetailId = ""
    @Published var similarForId = ""
    @Published var herbDeckSel = ""
    @Published var herbViewMode = "herb"
    @Published var quickChapterIdx = -1
    @Published var quickKw = ""
    @Published var quickMastered: [String] = []
    @Published var quickPickCi = -1
    @Published var quickPickGi = -1
    @Published var quickPickShow = false
    @Published var quickPickKey = ""

    // MARK: - 易混对比
    @Published var compareCategory = 0
    @Published var compareIndex = 0
    @Published var compareQuizShow = false
    @Published var compareQuizQs: [CompareQuizQuestion] = []
    @Published var compareQuizQIdx = 0
    @Published var compareQuizPicked = ""
    @Published var compareQuizScore = 0
    @Published var compareQuizFinished = false
    @Published var compareQuizIsHerb = false
    @Published var compareQuizPairIdx = 0
    @Published var compareQuizFromWrong = false

    // MARK: - 外观 / 护眼
    @Published var darkMode = false
    @Published var eyeGlassOpacity = 55
    @Published var eyeBgBrightness = 50
    @Published var eyeBgPath = ""
    @Published var eyeBgImage: UIImage? = nil
    @Published var eyeBgTip = ""
    @Published var largeFont = false
    @Published var showEyeBgSheet = false
    @Published var showEyeDisplaySheet = false
    @Published var cropImage: UIImage? = nil
    @Published var darkModeEyeBgLoaded = false

    // MARK: - 提醒
    @Published var remindOn = false
    @Published var remindHour = 20
    @Published var remindMin = 0
    @Published var remindTip = ""
    @Published var remindTimeOpen = false
    @Published var remindId = -1

    // MARK: - 我的
    @Published var mineSub = 0
    @Published var nickname = "鹈鹕镇医学生"
    @Published var avatarText = "医"
    @Published var avatarBgVal: Int64 = 0xFF5C9442
    @Published var avatarUri = ""
    @Published var avatarImage: UIImage? = nil
    @Published var avatarImgB64 = ""
    @Published var avatarTip = ""
    @Published var totalReviews = 0
    @Published var todayReviews = 0
    @Published var streakDays = 0
    @Published var lastStudyDate = ""
    @Published var showAvatar = false
    @Published var nickEdit = ""
    @Published var manKw = ""
    @Published var manDeck = "全部"
    @Published var editId = ""
    @Published var editTag = ""
    @Published var editDeck = ""
    @Published var editQ = ""
    @Published var editA = ""
    @Published var editN = ""
    @Published var editKey = false
    @Published var showImport = false
    @Published var importText = ""
    @Published var importDeck = "手太阴肺经"
    @Published var importTag = "定位与主治"
    @Published var importAsKey = false
    @Published var importTip = ""
    @Published var showBackup = false
    @Published var backupText = ""

    // MARK: - 学习报告
    @Published var examDateSaved = ""
    @Published var examDateInput = ""
    @Published var examDateTip = ""
    @Published var dailyGoal = 20
    @Published var studyDaily: [String: Int] = [:]

    // MARK: - 云端
    @Published var cloudUrl = ""
    @Published var cloudTip = ""
    @Published var cloudBusy = false
    @Published var cloudAvatarUrl = ""
    @Published var cloudAccount = ""
    @Published var cloudPwd = ""
    @Published var cloudLoggedIn = false
    @Published var cloudLoginTip = ""

    // MARK: - 更新
    @Published var updChecking = false
    @Published var updTip = ""
    @Published var updUrl = ""
    @Published var updVersionName = ""
    @Published var updNotes = ""
    @Published var updHasNew = false
    @Published var updDownloading = false
    @Published var updProgress = 0

    // MARK: - 非发布状态
    let defaults = UserDefaults.standard
    let synth = AVSpeechSynthesizer()
    let cloudRegistryUrl = "https://api.jsonstorage.net/v1/json/c5ccf1df-20c4-452a-b3f9-fcd329b783d4/ee2ae994-18c5-486b-b836-b86dcf8f78ce"
    let cloudKeyBuiltin = "61f20a41-e0b5-4f1a-8eaf-0c0be6263981"
    var avatarTipTemp = ""
    var examTimer: Timer? = nil

    init() {
        loadAll()
    }

    // MARK: - 本地文件路径
    func appSupportDir() -> URL {
        let fm = FileManager.default
        let base = fm.urls(for: .applicationSupportDirectory, in: .userDomainMask).first ?? fm.temporaryDirectory
        let dir = base.appendingPathComponent("Naizhongyi", isDirectory: true)
        if !fm.fileExists(atPath: dir.path) {
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    func eyeBgFileURL() -> URL {
        let dir = appSupportDir().appendingPathComponent("eye-bg", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir.appendingPathComponent("eye_bg.jpg")
    }

    func avatarFileURL() -> URL {
        let dir = appSupportDir().appendingPathComponent("avatars", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir.appendingPathComponent("avatar.jpg")
    }

    // MARK: - 资源加载
    func assetURL(_ name: String) -> URL? {
        let bundle = Bundle.main
        if let u = bundle.url(forResource: name, withExtension: "json") { return u }
        if let u = bundle.url(forResource: name, withExtension: "json", subdirectory: "Data") { return u }
        if let u = bundle.url(forResource: name, withExtension: "json", subdirectory: "Resources/Data") { return u }
        return nil
    }

    func loadJSON<T: Decodable>(_ name: String, as type: T.Type) -> T? {
        guard let url = assetURL(name) else { return nil }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            print("loadJSON \(name) failed: \(error)")
            return nil
        }
    }

    func loadAll() {
        let seed: [Card] = loadJSON("cards", as: [Card].self) ?? []
        cloze = loadJSON("cloze", as: [Cloze].self) ?? []
        compare = loadJSON("compare", as: [Cmp].self) ?? []
        chapters = loadJSON("quiz", as: [QuizCh].self) ?? []
        quickChapters = loadJSON("quick", as: [QuickChapter].self) ?? []

        // 合并已保存卡片（与安卓一致：内容+进度，自定义追加，删除的种子不恢复）
        let delList = (defaults.string(forKey: "deletedids") ?? "").split(separator: ",").map { String($0) }
        deletedIds = delList
        let del = Set(delList)
        var savedMap: [String: Card] = [:]
        if let raw = defaults.string(forKey: "savedcards"), let data = raw.data(using: .utf8),
           let arr = try? JSONDecoder().decode([Card].self, from: data) {
            for c in arr { savedMap[c.id] = c }
        }
        var merged: [Card] = []
        for sd in seed {
            if del.contains(sd.id) { continue }
            if let sv = savedMap[sd.id] {
                merged.append(Card(
                    id: sd.id,
                    deck: sv.deck.isEmpty ? sd.deck : sv.deck,
                    tag: sv.tag.isEmpty ? sd.tag : sv.tag,
                    question: sv.question.isEmpty ? sd.question : sv.question,
                    answer: sv.answer.isEmpty ? sd.answer : sv.answer,
                    needling: sv.needling,
                    isKey: sv.isKey, level: sv.level, next: sv.next
                ))
            } else {
                merged.append(sd)
            }
        }
        let seedIds = Set(seed.map { $0.id })
        for (id, sv) in savedMap where !seedIds.contains(id) && !del.contains(id) {
            merged.append(sv)
        }
        cards = merged

        // 个人资料
        if let raw = defaults.string(forKey: "profile"), let data = raw.data(using: .utf8),
           let po = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            if let v = po["nickname"] as? String { nickname = v }
            if let v = po["avatarText"] as? String { avatarText = v }
            if let v = po["avatarBg"] as? Int64 { avatarBgVal = v }
            if let v = po["avatarUri"] as? String { avatarUri = v }
            totalReviews = (po["totalReviews"] as? Int) ?? 0
            todayReviews = (po["todayReviews"] as? Int) ?? 0
            streakDays = (po["streakDays"] as? Int) ?? 0
            lastStudyDate = (po["lastStudyDate"] as? String) ?? ""
        }
        if lastStudyDate != todayStr() { todayReviews = 0 }
        nickEdit = nickname

        todayLearned = (defaults.string(forKey: "todaylearned") ?? "").split(separator: ",").map { String($0) }
        cloudUrl = defaults.string(forKey: "cloudurl") ?? ""
        cloudAvatarUrl = defaults.string(forKey: "cloudavatarurl") ?? ""
        cloudAccount = defaults.string(forKey: "cloudaccount") ?? ""
        cloudPwd = defaults.string(forKey: "cloudpwd") ?? ""
        cloudLoggedIn = !cloudAccount.isEmpty

        darkMode = defaults.bool(forKey: "darkmode")
        remindOn = defaults.bool(forKey: "remindon")
        remindHour = defaults.integer(forKey: "remindhour") == 0 ? 20 : defaults.integer(forKey: "remindhour")
        if defaults.object(forKey: "remindhour") != nil { remindHour = defaults.integer(forKey: "remindhour") }
        remindMin = defaults.integer(forKey: "remindmin")
        remindId = defaults.object(forKey: "remindid") != nil ? defaults.integer(forKey: "remindid") : -1

        eyeGlassOpacity = min(max(defaults.object(forKey: "eyeglassopacity") != nil ? defaults.integer(forKey: "eyeglassopacity") : 55, 30), 100)
        eyeBgBrightness = min(max(defaults.object(forKey: "eyebgbrightness") != nil ? defaults.integer(forKey: "eyebgbrightness") : 50, 0), 100)
        eyeBgPath = defaults.string(forKey: "eyebgpath") ?? ""
        largeFont = defaults.bool(forKey: "largefont")
        herbViewMode = defaults.string(forKey: "herbviewmode") ?? "herb"
        quickChapterIdx = defaults.object(forKey: "quickchapteridx") != nil ? defaults.integer(forKey: "quickchapteridx") : -1
        quickMastered = (defaults.string(forKey: "quickmastered") ?? "").split(separator: ",").map { String($0) }
        quizTypeFilter = defaults.string(forKey: "quiztypefilter") ?? "全部"
        quizHideDone = defaults.bool(forKey: "quizhidedone")
        quizAutoRemoveDone = defaults.object(forKey: "quizautoremovedone") != nil ? defaults.bool(forKey: "quizautoremovedone") : true
        favOnly = defaults.bool(forKey: "favonly")
        quizFavorites = (defaults.string(forKey: "quizfavorites") ?? "").split(separator: ",").map { String($0) }
        examDateSaved = defaults.string(forKey: "examdate") ?? ""
        examDateInput = examDateSaved
        dailyGoal = defaults.object(forKey: "dailygoal") != nil ? defaults.integer(forKey: "dailygoal") : 20
        if let raw = defaults.string(forKey: "studydaily"), let data = raw.data(using: .utf8),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            var m: [String: Int] = [:]
            for (k, v) in obj { m[k] = (v as? Int) ?? 0 }
            studyDaily = m
        }
        if let raw = defaults.string(forKey: "quiznotes"), let data = raw.data(using: .utf8),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            var m: [String: String] = [:]
            for (k, v) in obj { m[k] = (v as? String) ?? "" }
            quizNotes = m
        }
        if let raw = defaults.string(forKey: "quizcorrections"), let data = raw.data(using: .utf8),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            var m: [String: String] = [:]
            for (k, v) in obj { m[k] = (v as? String) ?? "" }
            quizCorrections = m
        }
        if !eyeBgPath.isEmpty {
            if let img = UIImage(contentsOfFile: eyeBgFileURL().path) {
                eyeBgImage = img
            } else {
                eyeBgPath = ""
                eyeBgTip = "自定义背景文件不可用，已恢复默认背景"
            }
        }
        if let savedB64 = defaults.string(forKey: "cloudavatarb64"), !savedB64.isEmpty,
           let data = Data(base64Encoded: savedB64), let img = UIImage(data: data) {
            avatarImage = img
            avatarImgB64 = savedB64
        }
        if avatarImage == nil, let img = UIImage(contentsOfFile: avatarFileURL().path) {
            avatarImage = img
        }
        wrongObj = parseWrong(defaults.string(forKey: "wrongbook") ?? "{}")
        let prog = defaults.string(forKey: "quizpos") ?? ""
        let parts = prog.split(separator: ":")
        if parts.count >= 2, let ci = Int(parts[0]), let qi = Int(parts[1]), ci >= 0, ci < chapters.count {
            qCh = ci
            qIdx = min(max(qi, 0), max(chapters[ci].questions.count - 1, 0))
        }
        loaded = true
    }

    // MARK: - 颜色（跟随主题/护眼设置）
    func eyeGlassSafe(_ kind: String) -> Int {
        var a: Int
        switch kind {
        case "main": a = min(max(eyeGlassOpacity, 30), 100)
        case "sub": a = min(max(eyeGlassOpacity - 10, 26), 100)
        default: a = min(max(eyeGlassOpacity + 9, 40), 100)
        }
        let hasCustom = !eyeBgPath.isEmpty && eyeBgImage != nil
        let bright = hasCustom ? min(max(eyeBgBrightness, 0), 100) : 50
        if bright > 50 {
            let f: Int
            if bright >= 100 {
                switch kind { case "main": f = 40; case "sub": f = 34; default: f = 50 }
            } else {
                switch kind { case "main": f = 36; case "sub": f = 30; default: f = 46 }
            }
            if a < f { a = f }
        }
        return min(max(a, 0), 100)
    }

    func glassColor(_ pct: Int, _ base: UInt32) -> Color {
        let a = Double(min(max(pct * 255 / 100, 0), 255)) / 255.0
        return Color(hex: base, alpha: a)
    }

    var bgC: Color { darkMode ? Color(hex: 0x080A09) : SV_BG }
    var cardC: Color { darkMode ? glassColor(eyeGlassSafe("main"), 0x101214) : SV_CARD }
    var cardDarkC: Color { darkMode ? glassColor(eyeGlassSafe("sub"), 0x0C1013) : SV_CARD_DARK }
    var textC: Color { darkMode ? Color(hex: 0xF4F6F5) : SV_TEXT }
    var subC: Color { darkMode ? Color(hex: 0xF4F6F5, alpha: 0.70) : SV_SUB }
    var woodC: Color { darkMode ? Color.white.opacity(0.35) : SV_WOOD }
    var woodLightC: Color { darkMode ? Color.white.opacity(0.25) : SV_WOOD_LIGHT }
    var barC: Color { darkMode ? glassColor(eyeGlassSafe("bar"), 0x080B0D) : SV_WOOD_BAR }
    var barBorderC: Color { darkMode ? Color.white.opacity(0.30) : Color(hex: 0x3D2411) }
    var accentC: Color { darkMode ? Color(hex: 0x8FB3A4) : SV_GREEN }
    var accentLightC: Color { darkMode ? Color(hex: 0xB6CCC2) : Color.white }
    var greenC: Color { darkMode ? Color(hex: 0x3F6458) : SV_GREEN }
    var dangerC: Color { darkMode ? Color(hex: 0x16181A) : SV_RED }
    var dangerTextC: Color { darkMode ? Color(hex: 0xF3F5F4) : Color.white }
    var goldC: Color { darkMode ? Color(hex: 0x8FB3A4) : SV_GOLD }
    var amberBgC: Color { darkMode ? Color(hex: 0x26423A, alpha: 0.70) : Color(hex: 0xF6E3B4) }
    var amberTextC: Color { darkMode ? Color(hex: 0xB6CCC2) : Color(hex: 0x7A4112) }
    var dividerC: Color { darkMode ? Color.white.opacity(0.20) : Color(hex: 0xD8C39E) }
    var pickedBgC: Color { darkMode ? Color(hex: 0x26423A, alpha: 0.70) : Color(hex: 0xF2D28B) }
    var wrongTextC: Color { darkMode ? Color(hex: 0xF3F5F4) : SV_RED }
    var darkGreenC: Color { darkMode ? Color(hex: 0x26423A) : SV_GOLD }
    var correctBgC: Color { darkMode ? Color(hex: 0x3F6458, alpha: 0.70) : Color(hex: 0xCDE6B5) }
    var summaryTextC: Color { darkMode ? Color(hex: 0xF4F6F5) : Color(hex: 0x111111) }
    var summaryTitleC: Color { darkMode ? Color(hex: 0xB6CCC2) : Color(hex: 0xD40000) }
    var summaryHeadBg: Color { darkMode ? Color(hex: 0x26423A) : Color(hex: 0x1F3BB3) }

    func fs(_ base: CGFloat) -> CGFloat {
        largeFont ? (base * 1.15) : base
    }

    func eyeOverlayPct() -> Int {
        Int((89.0 - Double(min(max(eyeBgBrightness, 0), 100)) * 0.38).rounded())
    }
    var eyeOverlayPct: Int { eyeOverlayPct() }

    // MARK: - 持久化
    func saveProfile() {
        let obj: [String: Any] = [
            "nickname": nickname, "avatarText": avatarText, "avatarBg": avatarBgVal,
            "avatarUri": avatarUri, "totalReviews": totalReviews, "todayReviews": todayReviews,
            "streakDays": streakDays, "lastStudyDate": lastStudyDate
        ]
        if let data = try? JSONSerialization.data(withJSONObject: obj), let str = String(data: data, encoding: .utf8) {
            defaults.set(str, forKey: "profile")
        }
    }

    func persistCards() {
        let payload: [[String: Any]] = cards.map { c in
            [
                "id": c.id, "deck": c.deck, "tag": c.tag, "question": c.question, "answer": c.answer,
                "needling": c.needling, "isKey": c.isKey, "level": c.level, "next": c.next
            ]
        }
        if let data = try? JSONSerialization.data(withJSONObject: payload), let str = String(data: data, encoding: .utf8) {
            defaults.set(str, forKey: "savedcards")
        }
        defaults.set(deletedIds.joined(separator: ","), forKey: "deletedids")
    }

    func recordStudy() {
        let t = todayStr()
        if lastStudyDate != t {
            streakDays = (lastStudyDate == yesterdayStr()) ? streakDays + 1 : 1
            todayReviews = 0
            lastStudyDate = t
        }
        todayReviews += 1
        totalReviews += 1
        saveProfile()
        var nd = studyDaily
        nd[t] = (nd[t] ?? 0) + 1
        studyDaily = nd
        saveV10Settings()
    }

    func boostLinked(_ text: String) {
        if text.isEmpty || cards.isEmpty { return }
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        var changed = false
        var nc = cards
        for i in nc.indices {
            let c = nc[i]
            if c.tag.count >= 2 && text.contains(c.tag) {
                if !c.isKey || c.next > now {
                    nc[i].isKey = true
                    nc[i].next = now
                    changed = true
                }
            }
        }
        if changed {
            cards = nc
            persistCards()
        }
    }

    func parseWrong(_ raw: String) -> [String: WrongStat] {
        var m: [String: WrongStat] = [:]
        guard let data = raw.data(using: .utf8) else { return m }
        if let obj = try? JSONDecoder().decode([String: WrongStat].self, from: data) { m = obj }
        return m
    }

    func saveWrong() {
        if let data = try? JSONEncoder().encode(wrongObj), let str = String(data: data, encoding: .utf8) {
            defaults.set(str, forKey: "wrongbook")
        }
    }

    func wrongRaw() -> String {
        if let data = try? JSONEncoder().encode(wrongObj), let str = String(data: data, encoding: .utf8) { return str }
        return "{}"
    }

    func saveProgress() {
        defaults.set("\(qCh):\(qIdx)", forKey: "quizpos")
    }

    func saveSettings() {
        defaults.set(darkMode, forKey: "darkmode")
        defaults.set(remindOn, forKey: "remindon")
        defaults.set(remindHour, forKey: "remindhour")
        defaults.set(remindMin, forKey: "remindmin")
        defaults.set(remindId, forKey: "remindid")
    }

    func saveV10Settings() {
        defaults.set(min(max(eyeGlassOpacity, 30), 100), forKey: "eyeglassopacity")
        defaults.set(min(max(eyeBgBrightness, 0), 100), forKey: "eyebgbrightness")
        defaults.set(eyeBgPath, forKey: "eyebgpath")
        defaults.set(largeFont, forKey: "largefont")
        defaults.set(herbViewMode, forKey: "herbviewmode")
        defaults.set(quickChapterIdx, forKey: "quickchapteridx")
        defaults.set(quickMastered.joined(separator: ","), forKey: "quickmastered")
        defaults.set(quizTypeFilter, forKey: "quiztypefilter")
        defaults.set(quizHideDone, forKey: "quizhidedone")
        defaults.set(quizAutoRemoveDone, forKey: "quizautoremovedone")
        defaults.set(favOnly, forKey: "favonly")
        defaults.set(quizFavorites.joined(separator: ","), forKey: "quizfavorites")
        defaults.set(examDateSaved, forKey: "examdate")
        defaults.set(dailyGoal, forKey: "dailygoal")
        if let data = try? JSONSerialization.data(withJSONObject: studyDaily), let str = String(data: data, encoding: .utf8) {
            defaults.set(str, forKey: "studydaily")
        }
        if let data = try? JSONSerialization.data(withJSONObject: quizNotes), let str = String(data: data, encoding: .utf8) {
            defaults.set(str, forKey: "quiznotes")
        }
        if let data = try? JSONSerialization.data(withJSONObject: quizCorrections), let str = String(data: data, encoding: .utf8) {
            defaults.set(str, forKey: "quizcorrections")
        }
    }

    func saveCloudConfig() {
        defaults.set(cloudUrl, forKey: "cloudurl")
        defaults.set(cloudAvatarUrl, forKey: "cloudavatarurl")
        defaults.set(cloudAccount, forKey: "cloudaccount")
        defaults.set(cloudPwd, forKey: "cloudpwd")
        defaults.set(avatarImgB64, forKey: "cloudavatarb64")
    }

    // MARK: - 记录与统计
    func record(ch: Int, qi: Int, ok: Bool) {
        let k = "\(ch)|\(qi)"
        var st = wrongObj[k] ?? WrongStat()
        st.attempts += 1
        let t = todayStr()
        if st.todayDate == t { st.todayCount += 1 } else { st.todayDate = t; st.todayCount = 1 }
        if ok { st.correct += 1; st.rightStreak += 1 } else { st.wrong += 1; st.rightStreak = 0 }
        wrongObj[k] = st
        saveWrong()
    }

    func isWrongPending(_ ch: Int, _ qi: Int) -> Bool {
        let st = wrongObj["\(ch)|\(qi)"]
        return st != nil && (st?.wrong ?? 0) > 0 && (st?.rightStreak ?? 0) < 2
    }

    func chDone(_ ch: Int) -> Int {
        if ch < 0 || ch >= chapters.count { return 0 }
        var n = 0
        for i in chapters[ch].questions.indices {
            if let st = wrongObj["\(ch)|\(i)"], st.attempts > 0 { n += 1 }
        }
        return n
    }

    func chWrong(_ ch: Int) -> Int {
        if ch < 0 || ch >= chapters.count { return 0 }
        var n = 0
        for i in chapters[ch].questions.indices where isWrongPending(ch, i) { n += 1 }
        return n
    }

    func totalWrong() -> Int {
        var n = 0
        for (_, st) in wrongObj where st.wrong > 0 && st.rightStreak < 2 { n += 1 }
        return n
    }

    func ansLetters(_ q: QuizQ) -> [String] {
        if q.options.count == 2 {
            return [q.answer.trimmingCharacters(in: .whitespacesAndNewlines) == "正确" ? "正确" : "错误"]
        }
        let parts = q.answer.split(separator: ",").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        return parts
    }

    func optLetter(_ oi: Int, _ isJudge: Bool, _ opt: String) -> String {
        if oi < 2 && isJudge { return opt }
        let scalar = UnicodeScalar(65 + oi) ?? UnicodeScalar(65)!
        return String(Character(scalar))
    }

    func isOk(_ q: QuizQ, _ pk: [String]) -> Bool {
        let ans = ansLetters(q)
        return pk.count == ans.count && pk.allSatisfy { ans.contains($0) }
    }

    func buildWrongPool() -> [(Int, Int)] {
        var out: [(Int, Int)] = []
        for ci in chapters.indices {
            for qi in chapters[ci].questions.indices where isWrongPending(ci, qi) {
                out.append((ci, qi))
            }
        }
        return out
    }

    func finishExam() {
        if examGraded { return }
        for (pi, cc) in examChL.enumerated() where pi < examQiL.count && cc < chapters.count {
            let qi = examQiL[pi]
            let qq = chapters[cc].questions[qi]
            let pk = examAnswers[pi] ?? []
            record(ch: cc, qi: qi, ok: isOk(qq, pk))
        }
        examGraded = true
    }

    func gradeCard(_ c: Card, _ res: Int) {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        guard let idx = cards.firstIndex(where: { $0.id == c.id }) else { return }
        switch res {
        case 0:
            cards[idx].level = 0
            cards[idx].next = now + 60000
        case 1:
            if cards[idx].level == 0 {
                cards[idx].next = now + 12 * 3600 * 1000
            } else {
                let d = max(0.5, EBB_DAYS[min(cards[idx].level, EBB_DAYS.count - 1)] * 0.5)
                cards[idx].next = now + Int64(d * 86400000.0)
            }
        default:
            cards[idx].level = min(cards[idx].level + 1, 7)
            let d = EBB_DAYS[min(cards[idx].level, EBB_DAYS.count - 1)]
            cards[idx].next = now + Int64(d * 86400000.0)
        }
        if !todayLearned.contains(c.id) {
            todayLearned.append(c.id)
            defaults.set(todayLearned.joined(separator: ","), forKey: "todaylearned")
        }
        recordStudy()
        cards = cards
        persistCards()
    }

    // MARK: - TTS
    func speak(_ text: String) {
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        u.rate = AVSpeechUtteranceDefaultSpeechRate
        if synth.isSpeaking { synth.stopSpeaking(at: .immediate) }
        synth.speak(u)
    }

    // MARK: - 提醒
    func applyDailyReminder() {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["nzy-daily-remind"])
        if !remindOn {
            remindId = -1
            remindTip = "每日提醒已关闭"
            saveSettings()
            return
        }
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
            DispatchQueue.main.async {
                if !granted {
                    self.remindOn = false
                    self.remindId = -1
                    self.remindTip = "提醒开启失败，请在系统设置允许「通知」后重试"
                    self.saveSettings()
                    return
                }
                var comps = DateComponents()
                comps.hour = self.remindHour
                comps.minute = self.remindMin
                let trig = UNCalendarNotificationTrigger(dateMatching: comps, repeats: true)
                let content = UNMutableNotificationContent()
                content.title = "奶中医 · 每日提醒"
                content.body = "奶娃提醒你该复习了"
                content.sound = .default
                let req = UNNotificationRequest(identifier: "nzy-daily-remind", content: content, trigger: trig)
                center.add(req)
                self.remindId = 1000 + self.remindHour * 60 + self.remindMin
                self.remindTip = "已开启：每天 " + String(format: "%02d:%02d", self.remindHour, self.remindMin) + " 提醒你复习"
                self.saveSettings()
            }
        }
    }
}
