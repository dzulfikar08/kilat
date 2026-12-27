import Foundation

enum Emoji {
    /// From the Unicode names on the phone, so there is no list to ship.
    static let all: [(symbol: String, name: String)] = (0x231A...0x1FAFF).compactMap { n in
        guard let u = Unicode.Scalar(n), u.properties.isEmoji, n > 0x1F1FF || n < 0x1F1E6,
              !u.properties.isEmojiModifier, let name = u.properties.name else { return nil }
        return (u.properties.isEmojiPresentation ? String(u) : String(u) + "\u{FE0F}", name.lowercased())
    }

    static func find(_ q: String, limit: Int) -> [(symbol: String, name: String)] {
        let words = q.split(separator: " ")
        guard !words.isEmpty else { return [] }
        let hits = all.filter { e in words.allSatisfy { e.name.contains($0) } }
        let whole = { (n: String) in n.split(whereSeparator: { " -".contains($0) }).contains { $0 == words[0] } }
        return Array((hits.filter { whole($0.name) } + hits.filter { !whole($0.name) }).prefix(limit))
    }
}
