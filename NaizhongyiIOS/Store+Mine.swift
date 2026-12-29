import Foundation
import SwiftUI
import UIKit

// MARK: - 报告相关纯函数
func parseDay(_ s: String) -> Date? {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    return f.date(from: s)
}

func daysToDate(_ dateStr: String) -> Int? {
    guard let d = parseDay(dateStr) else { return nil }
    let cal = Calendar.current
    let a = cal.startOfDay(for: Date())
    let b = cal.startOfDay(for: d)
    return cal.dateComponents([.day], from: a, to: b).day
}

func dateKey(_ d: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "yyyy-MM-dd"
    return f.string(from: d)
}

func monthDay(_ d: Date) -> String {
    let f = DateFormatter()
    f.locale = Locale(identifier: "en_US_POSIX")
    f.dateFormat = "MM-dd"
    return f.string(from: d)
}

// MARK: - 网络请求
func cloudHttp(_ method: String, _ urlStr: String, _ body: String?) async throws -> String {
    guard let url = URL(string: urlStr) else { throw NSError(domain: "cloud", code: 1) }
    var req = URLRequest(url: url)
    req.httpMethod = method
    req.timeoutInterval = 30
    req.setValue("application/json", forHTTPHeaderField: "Content-Type")
    if let b = body { req.httpBody = b.data(using: .utf8) }
    let (data, resp) = try await URLSession.shared.data(for: req)
    let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
    let text = String(data: data, encoding: .utf8) ?? ""
    if code < 200 || code >= 300 { throw NSError(domain: "cloud", code: code) }
    return text
}

func jsonObject(_ text: String) -> [String: Any] {
    guard let data = text.data(using: .utf8),
          let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [:] }
    return obj
}

extension AppStore {
    func examCountdown() -> String {
        if examDateSaved.isEmpty { return "" }
        guard let d = daysToDate(examDateSaved) else { return "" }
        if d > 0 { return "距考试 \(d) 天" }
        if d == 0 { return "今天考试" }
        return "考试已过 \(-d) 天"
    }

    func chapAttempts(_ ci: Int) -> Int {
        guard ci >= 0 && ci < chapters.count else { return 0 }
        var n = 0
        for i in chapters[ci].questions.indices {
            if let w = wrongObj["\(ci)|\(i)"] { n += w.attempts }
        }
        return n
    }

    func chapCorrect(_ ci: Int) -> Int {
        guard ci >= 0 && ci < chapters.count else { return 0 }
        var n = 0
        for i in chapters[ci].questions.indices {
            if let w = wrongObj["\(ci)|\(i)"] { n += w.correct }
        }
        return n
    }

    func chapAcc(_ ci: Int) -> Int {
        let a = chapAttempts(ci)
        return a > 0 ? chapCorrect(ci) * 100 / a : 0
    }

    func weakList() -> [Int] {
        chapters.indices.filter { chapAttempts($0) >= 10 && chapAcc($0) < 70 }.sorted { chapAcc($0) < chapAcc($1) }
    }

    func reportToday() -> Int { studyDaily[todayStr()] ?? 0 }

    func dueCountAll() -> Int {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        return cards.filter { $0.deck != "__none__" && ($0.next == 0 || $0.next <= now) }.count
    }

    func pctText() -> String {
        var att = 0; var cor = 0
        for (_, v) in wrongObj { att += v.attempts; cor += v.correct }
        let p = att > 0 ? (Double(cor) * 1000.0 / Double(att)).rounded() / 10.0 : 0.0
        if p == Double(Int(p)) { return String(Int(p)) }
        return String(p)
    }

    func handleBatchImport() {
        let lines = importText.components(separatedBy: "\n")
        var nc = cards
        var added = 0
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        for (i, ln) in lines.enumerated() {
            let line = ln.trimmingCharacters(in: .whitespacesAndNewlines)
            if line.isEmpty { continue }
            let parts = line.replacingOccurrences(of: "｜", with: "|").components(separatedBy: "|")
            if parts.count >= 2 {
                let q = parts[0].trimmingCharacters(in: .whitespacesAndNewlines)
                let a = parts[1].trimmingCharacters(in: .whitespacesAndNewlines)
                let n = parts.count >= 3 ? parts[2].trimmingCharacters(in: .whitespacesAndNewlines) : ""
                if !q.isEmpty && !a.isEmpty {
                    let deck = importDeck.trimmingCharacters(in: .whitespacesAndNewlines)
                    let tag = importTag.trimmingCharacters(in: .whitespacesAndNewlines)
                    nc.append(Card(id: "\(now)_\(i)", deck: deck.isEmpty ? "未分类" : deck, tag: tag.isEmpty ? "知识点" : tag, question: q, answer: a, needling: n, isKey: importAsKey, level: 0, next: now))
                    added += 1
                }
            }
        }
        if added > 0 {
            cards = nc
            persistCards()
            importText = ""
            importTip = "已导入 \(added) 张新卡片"
        } else {
            importTip = "格式提示：每行输入“问题|答案|刺法(选填)”"
        }
    }

    // MARK: 头像与照片
    func ensureAvatarB64() {
        if avatarUri.isEmpty { return }
        if !avatarImgB64.isEmpty && avatarImage != nil { return }
        guard let bmp = avatarImage else { return }
        let maxDim = max(bmp.size.width, bmp.size.height, 1)
        let scale = min(1.0, 160.0 / maxDim)
        let newSize = CGSize(width: max(1, (bmp.size.width * scale).rounded()), height: max(1, (bmp.size.height * scale).rounded()))
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1
        let scaled = UIGraphicsImageRenderer(size: newSize, format: fmt).image { _ in
            bmp.draw(in: CGRect(origin: .zero, size: newSize))
        }
        avatarImage = scaled
        if let data = scaled.jpegData(compressionQuality: 0.62) {
            let b64 = data.base64EncodedString()
            if !b64.isEmpty && b64.count < 22000 {
                avatarImgB64 = b64
                avatarTip = "头像读取成功：已带上照片（约\(b64.count / 1024)KB），将随云端一起保存"
            } else {
                avatarTip = "头像读取失败：图片为空或过大，请重新选一次头像"
            }
        }
    }

    func setAvatarPhoto(_ img: UIImage) {
        let maxDim = max(img.size.width, img.size.height, 1)
        let scale = min(1.0, 160.0 / maxDim)
        let newSize = CGSize(width: max(1, (img.size.width * scale).rounded()), height: max(1, (img.size.height * scale).rounded()))
        let fmt = UIGraphicsImageRendererFormat()
        fmt.scale = 1
        let small = UIGraphicsImageRenderer(size: newSize, format: fmt).image { _ in
            img.draw(in: CGRect(origin: .zero, size: newSize))
        }
        avatarImage = small
        avatarUri = "avatar.jpg"
        if let data = small.jpegData(compressionQuality: 0.82) {
            try? data.write(to: avatarFileURL())
        }
        saveProfile()
        ensureAvatarB64()
    }

    func restoreAvatarFromB64(_ b64: String) -> String {
        guard let bytes = Data(base64Encoded: b64), !bytes.isEmpty, let img = UIImage(data: bytes) else {
            return "（头像还原失败：卡在「解码头像」，请把这句提示截图发我）"
        }
        avatarImage = img
        avatarImgB64 = b64
        try? bytes.write(to: avatarFileURL())
        avatarUri = "avatar.jpg"
        saveProfile()
        saveCloudConfig()
        return "（照片头像已还原（\(bytes.count)字节））"
    }

    // MARK: 备份
    func profileJson() -> [String: Any] {
        ["nickname": nickname, "avatarText": avatarText, "avatarBg": avatarBgVal, "avatarUri": avatarUri,
         "totalReviews": totalReviews, "todayReviews": todayReviews, "streakDays": streakDays, "lastStudyDate": lastStudyDate]
    }

    func cardsJson() -> [[String: Any]] {
        cards.map { c in
            ["id": c.id, "deck": c.deck, "tag": c.tag, "question": c.question, "answer": c.answer,
             "needling": c.needling, "isKey": c.isKey, "level": c.level, "next": c.next, "nextReviewTime": c.next]
        }
    }

    func makeBackupJson() -> String {
        let obj: [String: Any] = [
            "app": "herb-study-backup-v2",
            "exportedAt": String(Int64(Date().timeIntervalSince1970 * 1000)),
            "wrongBook": wrongRaw(),
            "quizProgress": "\(qCh):\(qIdx)",
            "profile": profileJson(),
            "cards": cardsJson(),
            "todayLearnedIds": todayLearned
        ]
        if let data = try? JSONSerialization.data(withJSONObject: obj), let s = String(data: data, encoding: .utf8) { return s }
        return "{}"
    }

    func importBackupJson(_ rawIn: String) -> String {
        do {
            guard let data = rawIn.data(using: .utf8), let dict = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                return "导入失败：JSON格式不正确，请粘贴完整备份文本"
            }
            if let wb = dict["wrongBook"] {
                let raw: String
                if let s = wb as? String { raw = s } else if let d = try? JSONSerialization.data(withJSONObject: wb), let s = String(data: d, encoding: .utf8) { raw = s } else { raw = "" }
                if !raw.isEmpty && raw != "{}" { wrongObj = parseWrong(raw); saveWrong() }
            }
            if let arr = dict["cardsMarked"] as? [Any], dict["cards"] == nil {
                let ids = Set(arr.compactMap { $0 as? String })
                cards = cards.map { c in
                    if ids.contains(c.id) { return Card(id: c.id, deck: c.deck, tag: c.tag, question: c.question, answer: c.answer, needling: c.needling, isKey: true, level: max(c.level, 1), next: c.next) }
                    return c
                }
                persistCards()
            }
            if let po = dict["profile"] as? [String: Any], po["nickname"] != nil {
                nickname = po["nickname"] as? String ?? nickname
                avatarText = po["avatarText"] as? String ?? avatarText
                avatarBgVal = (po["avatarBg"] as? NSNumber)?.int64Value ?? avatarBgVal
                avatarUri = po["avatarUri"] as? String ?? avatarUri
                totalReviews = po["totalReviews"] as? Int ?? totalReviews
                todayReviews = po["todayReviews"] as? Int ?? todayReviews
                streakDays = po["streakDays"] as? Int ?? streakDays
                lastStudyDate = po["lastStudyDate"] as? String ?? lastStudyDate
                saveProfile()
            }
            if let arr = dict["cards"] as? [[String: Any]], !arr.isEmpty {
                var nc: [Card] = []
                for o in arr {
                    var nx = (o["next"] as? NSNumber)?.int64Value ?? 0
                    if nx == 0 { nx = (o["nextReviewTime"] as? NSNumber)?.int64Value ?? 0 }
                    nc.append(Card(id: o["id"] as? String ?? "", deck: o["deck"] as? String ?? "", tag: o["tag"] as? String ?? "",
                                   question: o["question"] as? String ?? "", answer: o["answer"] as? String ?? "",
                                   needling: o["needling"] as? String ?? "", isKey: o["isKey"] as? Bool ?? false,
                                   level: o["level"] as? Int ?? 0, next: nx))
                }
                if !nc.isEmpty { cards = nc; persistCards() }
            }
            if let tl = dict["todayLearnedIds"] as? [Any] {
                let arr = tl.compactMap { $0 as? String }
                todayLearned = arr
                defaults.set(arr.joined(separator: ","), forKey: "todaylearned")
            }
            if let qp = dict["quizProgress"] as? String {
                let parts = qp.components(separatedBy: ":")
                if parts.count >= 2, let ci = Int(parts[0]), let qi = Int(parts[1]), ci >= 0, ci < chapters.count {
                    qCh = ci
                    qIdx = min(max(qi, 0), max(chapters[ci].questions.count - 1, 0))
                    saveProgress()
                }
            }
            return "导入成功：已恢复错题本、练习进度、卡片进度与个人资料"
        } catch {
            return "导入失败：JSON格式不正确，请粘贴完整备份文本"
        }
    }

    // MARK: 云同步
    func pwdHashOf(_ pw: String) -> String {
        var h: Int64 = 5381
        for u in ("nzy-cloud-" + pw).unicodeScalars {
            h = ((h &* 33) &+ Int64(u.value)) & 0xFFFFFFFF
        }
        return String(UInt64(h), radix: 36)
    }

    func pwdHashOld(_ pw: String) -> String {
        var h: Int64 = 5381
        for u in ("nzy-cloud-" + pw).unicodeScalars {
            h = ((h << 5) + h + Int64(u.value)) & 0x7fffffff
        }
        return String(UInt64(h), radix: 36)
    }

    func makeCloudPayload(withNext: Bool) -> String {
        var wbParts: [String] = []
        let tt = todayStr()
        for (k, v) in wrongObj {
            let ds: String
            if v.todayDate == tt { ds = "T" }
            else if v.todayDate.count == 10 { ds = String(v.todayDate.dropFirst(2)).replacingOccurrences(of: "-", with: "") }
            else { ds = v.todayDate }
            wbParts.append(k + "=" + "\(v.wrong),\(v.rightStreak),\(v.attempts),\(v.correct),\(v.todayCount),\(ds)")
        }
        var states: [String] = []
        for c in cards where c.level > 0 || c.isKey || c.next > 0 {
            let nx = withNext ? String(c.next) : "0"
            states.append(c.id + String(c.level) + (c.isKey ? "1" : "0") + "|" + nx)
        }
        let p: [String: Any] = [
            "app": "nzy-sync-v4",
            "profile": ["nickname": nickname, "avatarText": avatarText, "avatarBg": avatarBgVal, "avatarUri": "",
                        "totalReviews": totalReviews, "todayReviews": todayReviews, "streakDays": streakDays, "lastStudyDate": lastStudyDate],
            "wrongCompact": wbParts.joined(separator: ";"),
            "quizProgress": "\(qCh):\(qIdx)",
            "cardStates": states.joined(separator: ";"),
            "todayLearnedIds": todayLearned
        ]
        guard let data = try? JSONSerialization.data(withJSONObject: p), let out = String(data: data, encoding: .utf8) else { return "{}" }
        if out.count > 30000 && withNext { return makeCloudPayload(withNext: false) }
        return out
    }

    func importCloudPayload(_ rawIn: String) -> String {
        guard let data = rawIn.data(using: .utf8), let dict = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return "导入失败：云端记录格式不正确，请重新上传一次"
        }
        let wc = dict["wrongCompact"] as? String ?? ""
        if !wc.isEmpty {
            var wb: [String: WrongStat] = [:]
            let tt = todayStr()
            for ent in wc.components(separatedBy: ";") where !ent.isEmpty {
                guard let eq = ent.firstIndex(of: "=") else { continue }
                let key = String(ent[..<eq])
                let f = String(ent[ent.index(after: eq)...]).components(separatedBy: ",")
                let ds0 = f.count > 5 ? f[5] : ""
                let ds: String
                if ds0 == "T" { ds = tt }
                else if ds0.count == 6 && !ds0.contains("-") {
                    let s2 = "20" + ds0
                    let y = String(s2.prefix(4)); let m = String(s2.dropFirst(4).prefix(2)); let d = String(s2.suffix(2))
                    ds = y + "-" + m + "-" + d
                } else { ds = ds0 }
                func iv(_ i: Int) -> Int { i < f.count ? (Int(f[i]) ?? 0) : 0 }
                wb[key] = WrongStat(wrong: iv(0), rightStreak: iv(1), attempts: iv(2), correct: iv(3), todayCount: iv(4), todayDate: ds)
            }
            wrongObj = wb
            saveWrong()
        }
        let cs = dict["cardStates"] as? String ?? ""
        var stateMap: [String: (Int, Bool, Int64)] = [:]
        if !cs.isEmpty {
            for ent in cs.components(separatedBy: ";") where !ent.isEmpty {
                if let eq = ent.firstIndex(of: "="), ent.distance(from: ent.startIndex, to: eq) > 0 {
                    let key = String(ent[..<eq])
                    let f = String(ent[ent.index(after: eq)...]).components(separatedBy: ",")
                    let lv = f.count > 0 ? (Int(f[0]) ?? 0) : 0
                    let isk = f.count > 1 ? (f[1] == "1") : false
                    let nx = f.count > 2 ? (Int64(f[2]) ?? 0) : 0
                    stateMap[key] = (lv, isk, nx)
                } else if let bar = ent.firstIndex(of: "|"), ent.distance(from: ent.startIndex, to: bar) > 2 {
                    let head = String(ent[..<bar])
                    var idEnd = head.count - 1
                    while idEnd > 0 {
                        let ch = head[head.index(head.startIndex, offsetBy: idEnd - 1)]
                        if ch.isNumber { idEnd -= 1 } else { break }
                    }
                    let idPart = String(head.prefix(idEnd))
                    let lvPart = String(head[head.index(head.startIndex, offsetBy: idEnd)..<head.index(before: head.endIndex)])
                    let keyFlag = head.last == "1"
                    let nxStr = String(ent[ent.index(after: bar)...])
                    stateMap[idPart] = (Int(lvPart) ?? 0, keyFlag, Int64(nxStr) ?? 0)
                }
            }
        }
        if !stateMap.isEmpty {
            cards = cards.map { c in
                if let st = stateMap[c.id] {
                    return Card(id: c.id, deck: c.deck, tag: c.tag, question: c.question, answer: c.answer,
                                needling: c.needling, isKey: st.1, level: st.0, next: st.2)
                }
                return c
            }
            persistCards()
        }
        if let po = dict["profile"] as? [String: Any], po["nickname"] != nil {
            nickname = po["nickname"] as? String ?? nickname
            avatarText = po["avatarText"] as? String ?? avatarText
            avatarBgVal = (po["avatarBg"] as? NSNumber)?.int64Value ?? avatarBgVal
            totalReviews = po["totalReviews"] as? Int ?? totalReviews
            todayReviews = po["todayReviews"] as? Int ?? todayReviews
            streakDays = po["streakDays"] as? Int ?? streakDays
            lastStudyDate = po["lastStudyDate"] as? String ?? lastStudyDate
        }
        if let tl = dict["todayLearnedIds"] as? [Any] {
            let arr = tl.compactMap { $0 as? String }
            todayLearned = arr
            defaults.set(arr.joined(separator: ","), forKey: "todaylearned")
        }
        if let qp = dict["quizProgress"] as? String {
            let p2 = qp.components(separatedBy: ":")
            if p2.count >= 2, let ci = Int(p2[0]), let qi = Int(p2[1]), ci >= 0, ci < chapters.count {
                qCh = ci
                qIdx = min(max(qi, 0), max(chapters[ci].questions.count - 1, 0))
                saveProgress()
            }
        }
        saveProfile()
        var msg = "导入成功：已恢复错题本、练习进度、卡片进度与个人资料"
        if let emb = dict["avatarImgB64"] as? String, !emb.isEmpty {
            msg += restoreAvatarFromB64(emb)
        }
        return msg
    }

    func cloudKeyEncoded() -> String {
        cloudKeyBuiltin.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? cloudKeyBuiltin
    }

    @MainActor
    func cloudRegister() async {
        if cloudBusy { return }
        let acc = cloudAccount.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let pw = cloudPwd
        if acc.count < 3 { cloudLoginTip = "账号至少3个字符（如手机号、学号或英文名）"; return }
        if pw.count < 6 { cloudLoginTip = "密码至少6位，请重新输入"; return }
        cloudBusy = true
        cloudLoginTip = "正在注册…"
        do {
            ensureAvatarB64()
            let key = cloudKeyEncoded()
            let reg = jsonObject(try await cloudHttp("GET", cloudRegistryUrl, nil))
            var accounts = (reg["accounts"] as? [String: Any]) ?? [:]
            if accounts[acc] != nil { cloudLoginTip = "这个账号已被注册，请改用「登录」"; cloudBusy = false; return }
            let created = jsonObject(try await cloudHttp("POST", "https://api.jsonstorage.net/v1/json?apiKey=" + key, makeCloudPayload(withNext: true)))
            let uri = created["uri"] as? String ?? ""
            if uri.isEmpty { cloudLoginTip = "注册失败：云端未返回记录，请重试"; cloudBusy = false; return }
            var avUri = ""
            if !avatarImgB64.isEmpty {
                let av: [String: Any] = ["app": "nzy-avatar-v1", "avatarImgB64": avatarImgB64, "updatedAt": Date().description]
                if let d = try? JSONSerialization.data(withJSONObject: av), let body = String(data: d, encoding: .utf8),
                   let cav = try? await cloudHttp("POST", "https://api.jsonstorage.net/v1/json?apiKey=" + key, body) {
                    avUri = jsonObject(cav)["uri"] as? String ?? ""
                }
            }
            cloudAvatarUrl = avUri
            cloudUrl = uri
            cloudAccount = acc
            cloudLoggedIn = true
            var entry: [String: Any] = ["uri": uri, "pwdHash": pwdHashOf(pw)]
            if !avUri.isEmpty { entry["avatarUri"] = avUri }
            accounts[acc] = entry
            var reg2 = reg
            reg2["accounts"] = accounts
            if let d = try? JSONSerialization.data(withJSONObject: reg2), let body = String(data: d, encoding: .utf8) {
                _ = try await cloudHttp("PUT", cloudRegistryUrl + "?apiKey=" + key, body)
            }
            saveCloudConfig()
            cloudLoginTip = "注册成功 ✓ 已为你生成专属云记录，当前学习记录已上传。以后删App重装，登录同一账号就能找回。"
        } catch {
            cloudLoginTip = "注册失败：网络或云端异常，请检查网络后重试"
        }
        cloudBusy = false
    }

    @MainActor
    func cloudLogin() async {
        if cloudBusy { return }
        let acc = cloudAccount.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let pw = cloudPwd
        if acc.count < 3 { cloudLoginTip = "请输入账号"; return }
        if pw.isEmpty { cloudLoginTip = "请输入密码"; return }
        cloudBusy = true
        cloudLoginTip = "正在登录…"
        do {
            let reg = jsonObject(try await cloudHttp("GET", cloudRegistryUrl, nil))
            let accounts = (reg["accounts"] as? [String: Any]) ?? [:]
            guard let entry = accounts[acc] as? [String: Any], let uri = entry["uri"] as? String, !uri.isEmpty else {
                cloudLoginTip = "没有这个账号，请先点「注册新账号」"; cloudBusy = false; return
            }
            let storedHash = entry["pwdHash"] as? String ?? ""
            if storedHash != pwdHashOf(pw) && storedHash != pwdHashOld(pw) {
                cloudLoginTip = "密码不正确，请重新输入"; cloudBusy = false; return
            }
            if storedHash == pwdHashOld(pw) && storedHash != pwdHashOf(pw) {
                let key = cloudKeyEncoded()
                if let reg2 = try? await cloudHttp("GET", cloudRegistryUrl, nil) {
                    var o = jsonObject(reg2)
                    var acc2 = (o["accounts"] as? [String: Any]) ?? [:]
                    if var e2 = acc2[acc] as? [String: Any] {
                        e2["pwdHash"] = pwdHashOf(pw)
                        acc2[acc] = e2
                        o["accounts"] = acc2
                        if let d = try? JSONSerialization.data(withJSONObject: o), let body = String(data: d, encoding: .utf8) {
                            _ = try? await cloudHttp("PUT", cloudRegistryUrl + "?apiKey=" + key, body)
                        }
                    }
                }
            }
            cloudUrl = uri
            if let av = entry["avatarUri"] as? String, !av.isEmpty { cloudAvatarUrl = av }
            cloudAccount = acc
            cloudLoggedIn = true
            saveCloudConfig()
            cloudLoginTip = "登录成功 ✓ 已找回你的专属云记录，现在点「从云端下载」即可恢复。"
        } catch {
            cloudLoginTip = "登录失败：网络或云端异常，请检查网络后重试"
        }
        cloudBusy = false
    }

    func cloudLogout() {
        cloudLoggedIn = false
        cloudAccount = ""
        cloudPwd = ""
        cloudUrl = ""
        cloudAvatarUrl = ""
        cloudLoginTip = "已退出登录。重新登录同一账号即可找回云记录。"
        saveCloudConfig()
    }

    @MainActor
    func verifyCloudAvatar(_ url: String) async -> Bool {
        let t = cloudAvatarUrl.isEmpty ? url : cloudAvatarUrl
        guard let b = try? await cloudHttp("GET", t, nil) else { return false }
        return b.contains("nzy-avatar-v1") && b.contains("avatarImgB64")
    }

    @MainActor
    func syncRegistryAvatarUrl() async {
        do {
            let acc = cloudAccount.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            if acc.isEmpty || cloudAvatarUrl.isEmpty { return }
            let key = cloudKeyEncoded()
            let reg = jsonObject(try await cloudHttp("GET", cloudRegistryUrl, nil))
            var accounts = (reg["accounts"] as? [String: Any]) ?? [:]
            var entry = (accounts[acc] as? [String: Any]) ?? [:]
            entry["avatarUri"] = cloudAvatarUrl
            entry["uri"] = entry["uri"] as? String ?? cloudUrl
            entry["pwdHash"] = entry["pwdHash"] as? String ?? pwdHashOf(cloudPwd)
            accounts[acc] = entry
            var reg2 = reg
            reg2["accounts"] = accounts
            guard let d = try? JSONSerialization.data(withJSONObject: reg2), let body = String(data: d, encoding: .utf8) else { return }
            for _ in 0..<3 {
                _ = try await cloudHttp("PUT", cloudRegistryUrl + "?apiKey=" + key, body)
                let chk = try await cloudHttp("GET", cloudRegistryUrl, nil)
                if chk.contains(cloudAvatarUrl) { break }
            }
        } catch { }
    }

    @MainActor
    func saveCloudAvatar() async -> Bool {
        if avatarImgB64.isEmpty { return false }
        do {
            let key = cloudKeyEncoded()
            let av: [String: Any] = ["app": "nzy-avatar-v1", "avatarImgB64": avatarImgB64, "updatedAt": Date().description]
            guard let d = try? JSONSerialization.data(withJSONObject: av), let body = String(data: d, encoding: .utf8) else { return false }
            if cloudAvatarUrl.isEmpty {
                let created = jsonObject(try await cloudHttp("POST", "https://api.jsonstorage.net/v1/json?apiKey=" + key, body))
                let uri2 = created["uri"] as? String ?? ""
                if uri2.isEmpty { return false }
                cloudAvatarUrl = uri2
                saveCloudConfig()
                await syncRegistryAvatarUrl()
            } else {
                _ = try await cloudHttp("PUT", cloudAvatarUrl + "?apiKey=" + key, body)
            }
            return await verifyCloudAvatar(cloudAvatarUrl)
        } catch {
            return false
        }
    }

    @MainActor
    func restoreSeparateAvatar() async -> String {
        if cloudAvatarUrl.isEmpty { return "（云端暂时没有照片头像记录，请在原设备先上传一次）" }
        var step = "读取云端头像"
        do {
            let body = try await cloudHttp("GET", cloudAvatarUrl, nil)
            let d = jsonObject(body)
            let b64 = d["avatarImgB64"] as? String ?? ""
            if b64.isEmpty { return "（云端头像记录为空，请在原设备重新上传一次）" }
            step = "解码头像"
            return restoreAvatarFromB64(b64)
        } catch {
            return "（头像还原失败：卡在「" + step + "」，请把这句提示截图发我）"
        }
    }

    @MainActor
    func cloudUpload() async {
        if cloudBusy { return }
        if !cloudLoggedIn {
            cloudTip = "请先登录或注册账号，再上传。账号能保证删App重装后找得回来。"
            cloudLoginTip = cloudTip
            return
        }
        cloudBusy = true
        cloudTip = "正在上传学习记录到云端…"
        do {
            ensureAvatarB64()
            let payload = makeCloudPayload(withNext: true)
            let key = cloudKeyEncoded()
            var url = cloudUrl
            if url.isEmpty {
                let created = jsonObject(try await cloudHttp("POST", "https://api.jsonstorage.net/v1/json?apiKey=" + key, payload))
                url = created["uri"] as? String ?? ""
                if url.isEmpty { cloudTip = "上传失败：云端未返回链接，请重试"; cloudBusy = false; return }
                cloudUrl = url
                saveCloudConfig()
            } else {
                let sep = url.contains("?apiKey=") ? "&" : "?"
                _ = try await cloudHttp("PUT", url + sep + "apiKey=" + key, payload)
            }
            var avTip = "本次未带照片头像（当前不是照片头像或头像为空）"
            if !avatarImgB64.isEmpty {
                avTip = (await saveCloudAvatar()) ? "照片头像已确认传上云端" : "照片头像未确认传上云端，请把这句截图发我"
            }
            cloudTip = "上传成功 ✓ 学习记录已存到你的云端（账号：" + cloudAccount + "）；" + avTip
        } catch {
            cloudTip = "上传失败：网络或云端异常，请检查网络后重试"
        }
        cloudBusy = false
    }

    @MainActor
    func cloudDownload() async {
        if cloudBusy { return }
        if !cloudLoggedIn || cloudUrl.isEmpty {
            cloudTip = "请先登录账号再下载。登录成功后点「从云端下载」即可恢复。"
            cloudLoginTip = cloudTip
            return
        }
        cloudBusy = true
        cloudTip = "正在从云端下载学习记录…"
        do {
            let body = try await cloudHttp("GET", cloudUrl, nil)
            if body.isEmpty || body == "{}" {
                cloudTip = "云端暂无记录，先点一次「上传到云端」"
            } else {
                let tip = (body.contains("nzy-sync-v3") || body.contains("nzy-sync-v4")) ? importCloudPayload(body) : importBackupJson(body)
                var avMsg = ""
                if !(avatarImage != nil && !avatarImgB64.isEmpty) {
                    avMsg = await restoreSeparateAvatar()
                }
                cloudTip = "下载成功 ✓ " + tip + avMsg
            }
        } catch {
            cloudTip = "下载失败：网络或云端异常，请检查网络后重试"
        }
        cloudBusy = false
    }

    // MARK: 应用内更新（TrollStore 一键安装新版 IPA）
    @MainActor
    func checkUpdate(manual: Bool = true) async {
        if updChecking { return }
        updChecking = true
        updTip = "正在检查更新…"
        do {
            let body = try await cloudHttp("GET", UPDATE_MANIFEST_URL, nil)
            let o = jsonObject(body)
            let vc = (o["iosVersionCode"] as? NSNumber)?.intValue ?? 0
            let url = o["iosUrl"] as? String ?? ""
            if vc > APP_VERSION_CODE && !url.isEmpty {
                updHasNew = true
                updVersionName = o["iosVersionName"] as? String ?? ""
                updUrl = url
                updNotes = o["iosNotes"] as? String ?? ""
                updTip = "发现新版本 " + updVersionName + "，点下方「下载更新」"
            } else {
                updHasNew = false
                updTip = manual ? "已是最新版本" : ""
            }
        } catch {
            updHasNew = false
            updTip = manual ? "检查更新失败，请稍后再试" : ""
        }
        updChecking = false
    }

    @MainActor
    func downloadUpdate() {
        if updUrl.isEmpty || updDownloading { return }
        updDownloading = true
        updProgress = 0
        if let scheme = URL(string: "apple-magnifier://install?url=" + updUrl), UIApplication.shared.canOpenURL(scheme) {
            updTip = "正在交给 TrollStore 安装新版本…"
            UIApplication.shared.open(scheme, options: [:]) { [weak self] ok in
                DispatchQueue.main.async {
                    guard let self = self else { return }
                    self.updDownloading = false
                    self.updTip = ok ? "已交给 TrollStore：请在弹出的安装界面点「安装」；数据不会丢。" : "未能打开 TrollStore，请复制下载链接到 Safari 下载 IPA 后用 TrollStore 打开。"
                }
            }
            return
        }
        updTip = "未检测到 TrollStore（或未开启 URL Scheme）：请在 Safari 中打开下载页，下载 IPA 后用 TrollStore 打开安装。"
        if let url = URL(string: updUrl) {
            UIApplication.shared.open(url)
        }
        updDownloading = false
    }
}