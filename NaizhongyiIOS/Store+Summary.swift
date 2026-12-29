import Foundation

func sTableCell(_ row: String, _ idx: Int) -> String {
    let p = row.components(separatedBy: "|")
    return idx < p.count ? p[idx].trimmingCharacters(in: .whitespacesAndNewlines) : ""
}

private func reMatches(_ pattern: String, _ text: String) -> [NSTextCheckingResult] {
    guard let re = try? NSRegularExpression(pattern: pattern, options: []) else { return [] }
    return re.matches(in: text, options: [], range: NSRange(location: 0, length: (text as NSString).length))
}

/// 本章提要解析（对应安卓 sLinesOf / 鸿蒙 summaryLinesOf）
func sLinesOf(_ raw: String, _ chTitle: String) -> [SLine] {
    var out: [SLine] = []
    var s = raw.replacingOccurrences(of: "[内容提要]", with: " ").trimmingCharacters(in: .whitespacesAndNewlines)
    if s.hasPrefix(chTitle) { s = String(s.dropFirst(chTitle.count)).trimmingCharacters(in: .whitespacesAndNewlines) }
    if let nr = s.range(of: "注：") {
        let notePos = s.distance(from: s.startIndex, to: nr.lowerBound)
        let after = s[nr.upperBound...]
        if let rr = after.range(of: "药物学习具体要求"), let ar = s.range(of: "不作要求。", range: rr.upperBound..<s.endIndex) {
            s = (String(s[..<nr.lowerBound]) + " " + String(s[ar.upperBound...])).trimmingCharacters(in: .whitespacesAndNewlines)
        } else if let dr = after.range(of: "。") {
            let dotPos = s.distance(from: s.startIndex, to: dr.lowerBound)
            if dotPos - notePos < 40 {
                s = (String(s[..<nr.lowerBound]) + " " + String(s[dr.upperBound...])).trimmingCharacters(in: .whitespacesAndNewlines)
            }
        }
    }
    s = s.replacingOccurrences(of: "药名\\s*其他功用\\s*主治特点", with: " ", options: .regularExpression)
    s = s.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
    var compareText = ""
    if let cr = s.range(of: "[功用对比]") {
        compareText = String(s[cr.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
        s = String(s[..<cr.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
    }
    let hasDrug = s.range(of: "[★◆▲]", options: .regularExpression) != nil
    if !hasDrug && s.contains("神农本草经") && s.contains("本草纲目") {
        if let tr = s.range(of: "书名") {
            let pre = String(s[..<tr.lowerBound]).trimmingCharacters(in: .whitespacesAndNewlines)
            if !pre.isEmpty { out.append(SLine(kind: "body", title: "", text: pre)) }
        }
        out.append(SLine(kind: "thead", title: "", text: "书名|年代|作者|药数|主要成就"))
        out.append(SLine(kind: "trow", title: "", text: "神农本草经|秦汉|托名神农|365|1.我国现存第一部药学专著；2.总结了秦汉以前的药学成就；3.记载了中药的基本理论"))
        out.append(SLine(kind: "trow", title: "", text: "本草经集注|梁|陶弘景|730|1.总结了梁代以前的药学成就；2.首创药物自然属性分类法"))
        out.append(SLine(kind: "trow", title: "", text: "新修本草|唐|苏敬、李勣等|844|1.我国和世界上第一部药典；2.总结了唐代以前的药学成就；3.图文并茂"))
        out.append(SLine(kind: "trow", title: "", text: "证类本草|宋|唐慎微|1746|1.总结了宋代以前的药学成就；2.我国现存最早最完整的一部本草；3.保存了大量的本草学史料；4.首创在各药之后附列药方"))
        out.append(SLine(kind: "trow", title: "", text: "本草纲目|明|李时珍|1892|1.全面总结了明代以前的药学成就；2.完善了药物的自然属性分类法；3.我国医药科技史上的百科全书"))
        out.append(SLine(kind: "trow", title: "", text: "本草纲目拾遗|清|赵学敏|921|1.补《纲目》不足，纠《纲目》错误；2.新增了大量疗效确切的民间用药和外来药；3.保存了大量今已散失方药书籍的部分内容"))
        return out
    }
    if !hasDrug {
        let heads = reMatches("第[一二三四五六七八九十]+节", s).map { $0.range.location }
        if heads.isEmpty {
            if !s.isEmpty { out.append(SLine(kind: "body", title: "", text: s)) }
        } else {
            let ns = s as NSString
            let pre = ns.substring(with: NSRange(location: 0, length: heads[0])).trimmingCharacters(in: .whitespacesAndNewlines)
            if !pre.isEmpty { out.append(SLine(kind: "body", title: "", text: pre)) }
            for h in heads.indices {
                let end = h + 1 < heads.count ? heads[h + 1] : ns.length
                let seg = ns.substring(with: NSRange(location: heads[h], length: end - heads[h])).trimmingCharacters(in: .whitespacesAndNewlines)
                let toks = seg.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }
                var tt = seg
                var bd = ""
                if toks.count >= 2 {
                    tt = toks[0] + " " + toks[1]
                    if let r = seg.range(of: toks[1]) {
                        bd = String(seg[r.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
                    }
                }
                out.append(SLine(kind: "heading", title: "", text: tt))
                if !bd.isEmpty { out.append(SLine(kind: "body", title: "", text: bd)) }
            }
        }
    } else {
        let ns = s as NSString
        var cut = ns.length
        if let m = reMatches("第[一二三四五六七八九十]+节", s).first { cut = min(cut, m.range.location) }
        if let m = reMatches("[★◆▲]", s).first { cut = min(cut, m.range.location) }
        let intro = ns.substring(with: NSRange(location: 0, length: cut)).trimmingCharacters(in: .whitespacesAndNewlines)
        if !intro.isEmpty { out.append(SLine(kind: "body", title: "", text: intro)) }
        let rest = ns.substring(with: NSRange(location: cut, length: ns.length - cut))
        let restNS = rest as NSString
        let heads2 = reMatches("第[一二三四五六七八九十]+节", rest).map { $0.range.location }
        var ranges: [(Int, Int)] = []
        if heads2.isEmpty {
            ranges.append((0, restNS.length))
        } else {
            for h in heads2.indices {
                ranges.append((heads2[h], h + 1 < heads2.count ? heads2[h + 1] : restNS.length))
            }
        }
        for (a, b) in ranges {
            let segText = restNS.substring(with: NSRange(location: a, length: b - a))
            let segNS = segText as NSString
            var headText: String
            if let m = reMatches("[★◆▲]", segText).first {
                headText = segNS.substring(to: m.range.location)
            } else {
                headText = segText
            }
            headText = headText.trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "药名\\s*其他功用\\s*主治特点\\s*$", with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: "^.*药名\\s*其他功用\\s*主治特点", with: "", options: .regularExpression)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !headText.isEmpty {
                out.append(SLine(kind: "heading", title: "", text: headText.replacingOccurrences(of: ">>", with: "：")))
            }
            let dMatches = reMatches("[★◆▲]([^★◆▲]*?)(?=[★◆▲]|参考药物|备注|$)", segText)
            for dm in dMatches {
                guard dm.numberOfRanges >= 2, dm.range(at: 1).location != NSNotFound else { continue }
                let sym = segNS.substring(with: NSRange(location: dm.range.location, length: 1))
                var seg2 = segNS.substring(with: dm.range(at: 1)).trimmingCharacters(in: .whitespacesAndNewlines)
                seg2 = seg2.replacingOccurrences(of: "药名\\s*其他功用\\s*主治特点\\s*", with: "", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
                seg2 = seg2.replacingOccurrences(of: "^.*药名\\s*其他功用\\s*主治特点\\s*", with: "", options: .regularExpression).trimmingCharacters(in: .whitespacesAndNewlines)
                if seg2.isEmpty { continue }
                let s2NS = seg2 as NSString
                var nm: String
                if let m = reMatches("^[^：，\\s。]+", seg2).first {
                    nm = s2NS.substring(with: m.range)
                } else {
                    nm = String(seg2.prefix(6))
                }
                var bd2 = seg2.count > nm.count ? String(seg2.dropFirst(nm.count)).trimmingCharacters(in: .whitespacesAndNewlines) : ""
                if bd2.isEmpty { bd2 = seg2 }
                out.append(SLine(kind: "drug", title: sym + nm, text: bd2))
            }
            if let rp = segText.range(of: "参考药物") {
                let np = segText.range(of: "备注")
                let end = (np != nil && np!.lowerBound > rp.lowerBound) ? np!.lowerBound : segText.endIndex
                var body = String(segText[rp.upperBound..<end]).trimmingCharacters(in: .whitespacesAndNewlines)
                if body.hasPrefix("：") { body.removeFirst() }
                body = body.trimmingCharacters(in: .whitespacesAndNewlines)
                out.append(SLine(kind: "body", title: "", text: "参考药物：" + body))
            }
            if let np = segText.range(of: "备注") {
                var body = String(segText[np.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
                if body.hasPrefix("：") { body.removeFirst() }
                body = body.trimmingCharacters(in: .whitespacesAndNewlines)
                out.append(SLine(kind: "body", title: "", text: "备注：" + body))
            }
        }
    }
    if !compareText.isEmpty {
        out.append(SLine(kind: "heading", title: "", text: "[功用对比]"))
        out.append(SLine(kind: "body", title: "", text: compareText))
    }
    if out.isEmpty && !s.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        out.append(SLine(kind: "body", title: "", text: s.trimmingCharacters(in: .whitespacesAndNewlines)))
    }
    return out
}
