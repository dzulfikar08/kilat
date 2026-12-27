import Foundation

struct Target: Codable, Identifiable, Equatable, Sendable {
    let id: String
    var name: String
    var aliases: [String] = []
    var url: String
    /// iOS can tell whether it is installed (its scheme is in LSApplicationQueriesSchemes).
    var detect = false
    var custom = false
}

struct Row: Identifiable, Equatable {
    enum Action: Equatable { case app(Target), web(URL), copy(String) }
    let id: String
    let title: String
    let detail: String
    let badge: String
    let action: Action
}

/// What was opened, and how often of late.
struct Usage: Codable, Equatable {
    struct Count: Codable, Equatable { var value: Double; var last: Date }
    var counts: [String: Count] = [:]
    /// The app last opened with exactly this text.
    var learned: [String: String] = [:]

    func weight(_ id: String, now: Date) -> Double {
        guard let c = counts[id] else { return 0 }
        return c.value * pow(0.5, max(0, now.timeIntervalSince(c.last)) / (14 * 86400))
    }

    mutating func opened(_ id: String, query: String, now: Date = .now) {
        counts[id] = Count(value: weight(id, now: now) + 1, last: now)
        let q = Search.fold(query)
        if !q.isEmpty { learned[q] = id }
    }
}

struct Search {
    struct Entry { let target: Target; let names: [String]; let capitals: String }
    let entries: [Entry]

    init(_ targets: [Target]) {
        entries = targets.map { t in
            // The capitals count as initials: GitHub is "gh", FaceTime "ft".
            Entry(target: t, names: ([t.name] + t.aliases).map(Self.fold), capitals: Self.fold(t.name.filter(\.isUppercase)))
        }
    }

    static func fold(_ s: String) -> String {
        s.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: nil).trimmingCharacters(in: .whitespaces)
    }

    static let engines: [(key: String, name: String, url: String)] = [
        ("g", "Google", "https://www.google.com/search?q="),
        ("w", "Wikipedia", "https://en.wikipedia.org/w/index.php?search="),
        ("yt", "YouTube", "https://www.youtube.com/results?search_query="),
        ("gh", "GitHub", "https://github.com/search?q="),
        ("m", "Maps", "https://maps.apple.com/?q="),
        ("as", "App Store", "itms-apps://apps.apple.com/search?term="),
    ]

    func rows(_ text: String, usage: Usage, now: Date = .now) -> [Row] {
        let raw = text.trimmingCharacters(in: .whitespaces)
        let q = Self.fold(raw)
        guard !q.isEmpty else {
            return entries.enumerated()
                .map { (n: $0.offset, t: $0.element.target, w: usage.weight($0.element.target.id, now: now)) }
                .sorted { $0.w != $1.w ? $0.w > $1.w : $0.n < $1.n }
                .map { Self.row($0.t) }
        }
        var top: [Row] = []
        if let v = Calculator.evaluate(raw) {
            top.append(Row(id: "calc", title: Calculator.format(v), detail: "Copy", badge: "=", action: .copy(Calculator.plain(v))))
        }
        if let space = q.firstIndex(of: " ") {
            let key = q[..<space]
            let rest = String(raw[raw.index(after: raw.firstIndex(of: " ")!)...]).trimmingCharacters(in: .whitespaces)
            if key == "em" {
                let found = Emoji.find(Self.fold(rest), limit: 7)
                if !found.isEmpty {
                    return found.map { Row(id: "em" + $0.symbol, title: $0.name.capitalized, detail: "Copy", badge: $0.symbol, action: .copy($0.symbol)) }
                }
            }
            if let e = Self.engines.first(where: { $0.key == key }), let r = Self.web(e, rest) { top.append(r) }
        } else if q.contains("."), let url = URL(string: raw.contains("://") ? raw : "https://" + raw),
                  let end = url.host()?.split(separator: ".").last, end.count > 1, end.allSatisfy(\.isLetter), url.host()!.contains(".") {
            top.append(Row(id: "url", title: raw, detail: "Open", badge: "↗", action: .web(url)))
        }

        let hits = entries.compactMap { e -> (Target, Double, Double)? in
            let initials = q.count > 1 && e.capitals.hasPrefix(q) ? 68.0 : 0
            guard let m = (e.names.map { Self.match(q, $0) } + [initials]).max(), m > 0 else { return nil }
            let boost = min(20, log2(1 + usage.weight(e.target.id, now: now)) * 5)
            return (e.target, m, m + boost + (usage.learned[q] == e.target.id ? 60 : 0))
        }.sorted { $0.2 != $1.2 ? $0.2 > $1.2 : $0.0.name < $1.0.name }

        let apps = hits.prefix(6).map { Self.row($0.0) }
        let google = top.contains { $0.id == "web-g" } ? [] : [Self.web(Self.engines[0], raw)].compactMap { $0 }
        // Only scattered letters matched: a web search is the better guess for Enter.
        let strong = hits.contains { $0.1 >= 50 }
        return top + (strong || q.count < 4 ? apps + google : google + apps)
    }

    private static func web(_ e: (key: String, name: String, url: String), _ words: String) -> Row? {
        var ok = CharacterSet.alphanumerics
        ok.insert(charactersIn: "-._~")
        guard !words.isEmpty, let p = words.addingPercentEncoding(withAllowedCharacters: ok), let url = URL(string: e.url + p) else { return nil }
        return Row(id: "web-" + e.key, title: words, detail: "Search \(e.name)", badge: "?", action: .web(url))
    }

    private static func row(_ t: Target) -> Row {
        Row(id: t.id, title: t.name, detail: "", badge: String(t.name.prefix(1)).uppercased(), action: .app(t))
    }

    static func match(_ q: String, _ name: String) -> Double {
        // A little less for longer names, so "x" finds X before Xcode.
        let trim = Double(min(name.count, 30)) / 10
        if name == q { return 100 }
        if name.hasPrefix(q) { return 90 - trim }
        let words = name.split(separator: " ")
        if words.contains(where: { $0.hasPrefix(q) }) { return 75 - trim }
        if q.count > 1, String(words.compactMap(\.first)).hasPrefix(q) { return 70 - trim }
        guard q.count > 1 else { return 0 }
        if name.contains(q) { return 50 - trim }
        var rest = Substring(name)
        for c in q {
            guard let at = rest.firstIndex(of: c) else { return 0 }
            rest = rest[rest.index(after: at)...]
        }
        return 30 - trim
    }
}
