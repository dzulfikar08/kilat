import Foundation
import Testing
@testable import Kilat

private func first(_ q: String, _ u: Usage = Usage()) -> Row? { Search(Catalog.all).rows(q, usage: u).first }

@Test func findsApps() {
    for (q, name) in [("wa", "WhatsApp"), ("ig", "Instagram"), ("yt", "YouTube"), ("gm", "Gmail"), ("x", "X"), ("fm", "Find My"),
                      ("maps", "Maps"), ("spo", "Spotify"), ("SET", "Settings"), ("gh", "GitHub"), ("ft", "FaceTime"), ("as", "App Store")] {
        #expect(first(q)?.title == name, "\(q)")
    }
}

@Test func learnsWhatWasOpened() {
    let google = Catalog.all.first { $0.name == "Google Maps" }!
    var u = Usage()
    #expect(first("maps", u)?.title == "Maps")
    u.opened(google.id, query: "Maps ")
    #expect(first("maps", u)?.title == "Google Maps")
    #expect(first("", u)?.title == "Google Maps")
    #expect(abs(u.weight(google.id, now: .now.addingTimeInterval(14 * 86400)) - 0.5) < 0.01)
}

@Test func webAndLinks() {
    #expect(first("w hemoglobin")?.action == .web(URL(string: "https://en.wikipedia.org/w/index.php?search=hemoglobin")!))
    #expect(first("g a&b c")?.action == .web(URL(string: "https://www.google.com/search?q=a%26b%20c")!))
    #expect(first("apple.com")?.action == .web(URL(string: "https://apple.com")!))
    #expect(first("why is the sky blue")?.id == "web-g")
    #expect(first("zzzzz")?.id == "web-g")
    for q in [" ", ".", "a.", "://", "g ", "em ", "%", "(((", "http://", "é ü", "1.2.3"] { _ = first(q) }
}

@Test func calculates() {
    for (q, v) in [("12*(3+4)/5", 16.8), ("2^3^2", 512), ("-3+5", 2), ("50+10%", 55), ("200*15%", 30), ("1,500+1", 1501),
                   ("1.5×2", 3), ("2^-1", 0.5), ("25.000+1", 26)] {
        #expect(abs((Calculator.evaluate(q, decimal: ".") ?? .nan) - v) < 1e-9, "\(q)")
    }
    #expect(Calculator.evaluate("25.000+1", decimal: ",") == 25001)
    #expect(Calculator.evaluate("1.5*2", decimal: ",") == 3)
    for q in ["12", "-5", "2+", "1/0", "a+1", "()", "3x", "1..2+1"] { #expect(Calculator.evaluate(q, decimal: ".") == nil, "\(q)") }
}

@Test func findsEmoji() {
    #expect(first("em blood")?.badge == "🩸")
    #expect(Emoji.all.count > 1000)
}

@Test func catalogIsSound() {
    let asked = Bundle.main.object(forInfoDictionaryKey: "LSApplicationQueriesSchemes") as? [String] ?? []
    #expect(asked.count <= 25)
    #expect(Set(asked) == Set(Catalog.all.filter(\.detect).compactMap { URL(string: $0.url)?.scheme }))
    #expect(Set(Catalog.all.map(\.id)).count == Catalog.all.count)
}

@MainActor @Test func hidesWhatCannotOpenAndRemembers() {
    let store = UserDefaults(suiteName: "test")!
    store.removePersistentDomain(forName: "test")
    let m = Model(store: store)
    let notes = Catalog.all.first { $0.name == "Notes" }!
    #expect(m.shown(notes))
    m.finished(notes, typed: "no", ok: false)
    m.add(name: "BCA", url: "shortcuts://run-shortcut?name=BCA")
    let again = Model(store: store)
    #expect(!again.shown(notes))
    again.query = "bca"
    #expect(again.rows.first?.title == "BCA")
}

@Test func isFast() {
    let s = Search(Catalog.all)
    let t = ContinuousClock().measure { for _ in 0..<100 { for q in ["w", "wa", "what", "instagram"] { _ = s.rows(q, usage: Usage()) } } }
    print("KILAT per search:", t / 400)
    #expect(t / 400 < .milliseconds(8))
}
