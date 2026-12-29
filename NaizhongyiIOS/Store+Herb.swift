import Foundation
import AVFoundation

let HERB_DECK_ORDER: [String] = [
    "中药总论", "解表药", "清热药", "泻下药", "祛风湿药", "化湿药", "利水渗湿药", "温里药", "理气药", "消食药",
    "止血药", "活血化瘀药", "化痰止咳平喘药", "平肝息风药", "安神药", "补虚药", "收涩药", "驱虫药", "外用药",
    "开窍药", "涌吐药", "攻毒杀虫止痒药", "拔毒化腐生肌药"
]

struct SpeechItem: Equatable {
    var text: String
    var label: String
}

final class HerbModel: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var searchPick = ""
    @Published var quickPick = ""
    @Published var playing = false
    @Published var queue: [SpeechItem] = []
    @Published var qIdx = 0
    @Published var label = ""
    @Published var doneTip = ""
    @Published var speedIdx = 1

    private let synth = AVSpeechSynthesizer()
    private var currentUtterance: AVSpeechUtterance?

    override init() {
        super.init()
        synth.delegate = self
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func speedLabel() -> String {
        switch speedIdx {
        case 0: return "0.8x"
        case 2: return "1.2x"
        default: return "1.0x"
        }
    }

    private func rate() -> Float {
        let base = AVSpeechUtteranceDefaultSpeechRate
        switch speedIdx {
        case 0: return base * 0.85
        case 2: return base * 1.15
        default: return base
        }
    }

    func speakQueueCurrent() {
        if queue.isEmpty || qIdx < 0 || qIdx >= queue.count { playing = false; return }
        label = queue[qIdx].label
        let u = AVSpeechUtterance(string: queue[qIdx].text)
        u.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        u.rate = rate()
        currentUtterance = u
        synth.stopSpeaking(at: .immediate)
        synth.speak(u)
    }

    func startQueue(_ items: [SpeechItem]) {
        if items.isEmpty { doneTip = "没有可朗读的记忆组"; return }
        queue = items
        qIdx = 0
        playing = true
        doneTip = ""
        speakQueueCurrent()
    }

    func stop() {
        synth.stopSpeaking(at: .immediate)
        playing = false
        label = ""
        currentUtterance = nil
    }

    func prev() {
        if qIdx > 0 { qIdx -= 1; speakQueueCurrent() }
    }

    func next() {
        if qIdx + 1 < queue.count { qIdx += 1; speakQueueCurrent() }
    }

    func cycleSpeed() {
        speedIdx = (speedIdx + 1) % 3
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, self.currentUtterance === utterance else { return }
            if self.playing && self.qIdx + 1 < self.queue.count {
                self.qIdx += 1
                self.speakQueueCurrent()
            } else if self.playing {
                self.playing = false
                self.label = ""
                self.doneTip = "朗读结束"
            }
        }
    }
}

extension AppStore {
    var herbCards: [Card] { cards.filter { HERB_DECK_ORDER.contains($0.deck) } }

    func herbSearchResults() -> [Card] {
        let kw = herbKw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if kw.isEmpty { return [] }
        let terms = kw.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
        return Array(herbCards.filter { c in
            let hay = (c.tag + " " + c.question + " " + c.answer + " " + c.needling + " " + c.deck).lowercased()
            return terms.allSatisfy { hay.contains($0) }
        }.prefix(60))
    }

    var herbDeckList: [String] {
        let hc = herbCards
        return HERB_DECK_ORDER.filter { d in hc.contains(where: { $0.deck == d }) }
    }

    func similarHerbs(_ c: Card) -> [Card] {
        let kws = ["清热", "祛风", "活血", "化痰", "止咳", "利水", "补气", "止血", "安神", "解表", "理气", "温里", "化湿", "消食", "平肝", "收涩", "止痛", "解毒"]
        return Array(herbCards.filter { it in
            it.id != c.id && it.deck == c.deck && kws.contains { kw in c.answer.contains(kw) && it.answer.contains(kw) }
        }.prefix(6))
    }

    func quickMasteredCount(_ ci: Int) -> Int {
        if ci < 0 || ci >= quickChapters.count { return 0 }
        var n = 0
        for gi in quickChapters[ci].groups.indices where quickMastered.contains("\(ci)|\(gi)") { n += 1 }
        return n
    }

    var quickTotalGroups: Int { quickChapters.reduce(0) { $0 + $1.groups.count } }

    func quickGroupHasTips(_ g: QuickGroup) -> Bool {
        g.paragraphs.contains { $0.kind == "tip" && !$0.text.isEmpty }
    }

    func isQuickMastered(_ ci: Int, _ gi: Int) -> Bool {
        quickMastered.contains("\(ci)|\(gi)")
    }

    func toggleQuickMastered(_ ci: Int, _ gi: Int) {
        let k = "\(ci)|\(gi)"
        if quickMastered.contains(k) { quickMastered = quickMastered.filter { $0 != k } } else { quickMastered.append(k) }
        saveV10Settings()
    }

    func startQuickPractice() {
        var all: [(Int, Int)] = []
        var un: [(Int, Int)] = []
        for (ci, ch) in quickChapters.enumerated() {
            for gi in ch.groups.indices {
                all.append((ci, gi))
                if !quickMastered.contains("\(ci)|\(gi)") { un.append((ci, gi)) }
            }
        }
        let pool = un.isEmpty ? all : un
        if pool.isEmpty { return }
        let nx = pool.randomElement() ?? (0, 0)
        quickPickCi = nx.0
        quickPickGi = nx.1
        quickPickShow = false
        quickPickKey = "\(nx.0)-\(nx.1)-\(Int(Date().timeIntervalSince1970 * 1000))"
        quickKw = ""
        herbViewMode = "quick"
        saveV10Settings()
    }

    func groupSpeech(_ g: QuickGroup) -> String {
        g.paragraphs.map { $0.kind == "tip" ? "口诀：" + $0.text : $0.text }.joined(separator: " ")
    }

    func startListenUnmastered(ui: HerbModel) {
        var items: [SpeechItem] = []
        for (ci, ch) in quickChapters.enumerated() {
            for (gi, g) in ch.groups.enumerated() where !isQuickMastered(ci, gi) {
                items.append(SpeechItem(text: groupSpeech(g), label: ch.title + " · " + g.label))
            }
        }
        if items.isEmpty { ui.doneTip = "已全部掌握，没有未掌握的记忆组"; return }
        ui.startQueue(items)
    }

    func startListenChapter(ui: HerbModel, _ ci: Int) {
        guard ci >= 0 && ci < quickChapters.count else { return }
        let ch = quickChapters[ci]
        if ch.groups.isEmpty { ui.doneTip = "本章暂无记忆组"; return }
        ui.startQueue(ch.groups.map { SpeechItem(text: groupSpeech($0), label: ch.title + " · " + $0.label) })
    }

    func speakQuickGroup(ui: HerbModel, _ g: QuickGroup, _ chapterTitle: String) {
        ui.startQueue([SpeechItem(text: groupSpeech(g), label: chapterTitle + " · " + g.label)])
    }
}
