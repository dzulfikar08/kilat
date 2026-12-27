import SwiftUI

@MainActor @Observable
final class Model {
    var query = ""
    var note: String?
    private(set) var usage: Usage
    private(set) var custom: [Target]
    /// The user's own choice, or false after iOS refused to open it.
    private(set) var overrides: [String: Bool]
    private var detected: [String: Bool]
    private var search = Search([])
    private let store: UserDefaults

    init(store: UserDefaults = .standard) {
        self.store = store
        func load<T: Decodable>(_ key: String, _ empty: T) -> T {
            store.data(forKey: key).flatMap { try? JSONDecoder().decode(T.self, from: $0) } ?? empty
        }
        usage = load("usage", Usage())
        custom = load("custom", [])
        overrides = load("overrides", [:])
        detected = load("detected", [:])
        if detected.isEmpty { detect() } else { rebuild() }
    }

    var everything: [Target] { custom + Catalog.all }
    var rows: [Row] { search.rows(query, usage: usage) }

    func shown(_ t: Target) -> Bool { overrides[t.id] ?? detected[t.id] ?? true }

    func detect() {
        var found: [String: Bool] = [:]
        for t in Catalog.all where t.detect {
            if let url = URL(string: t.url) { found[t.id] = UIApplication.shared.canOpenURL(url) }
        }
        if found != detected {
            detected = found
            save(found, "detected")
        }
        rebuild()
    }

    func set(_ t: Target, shown: Bool) {
        overrides[t.id] = shown
        save(overrides, "overrides")
        rebuild()
    }

    func add(name: String, url: String) {
        custom.append(Target(id: UUID().uuidString, name: name, url: url, custom: true))
        save(custom, "custom")
        rebuild()
    }

    func remove(_ t: Target) {
        custom.removeAll { $0.id == t.id }
        save(custom, "custom")
        rebuild()
    }

    func run(_ row: Row) {
        note = nil
        switch row.action {
        case .copy(let text):
            UIPasteboard.general.string = text
            note = "Copied \(text)"
        case .web(let url):
            UIApplication.shared.open(url)
        case .app(let t):
            guard let url = URL(string: t.url) else { return }
            let typed = query
            UIApplication.shared.open(url) { ok in
                Task { @MainActor in self.finished(t, typed: typed, ok: ok) }
            }
        }
    }

    func finished(_ t: Target, typed: String, ok: Bool) {
        if ok {
            usage.opened(t.id, query: typed)
            save(usage, "usage")
        } else if t.custom {
            note = "iOS couldn’t open \(t.name). Check its link."
        } else {
            set(t, shown: false)
            note = "iOS couldn’t open \(t.name), so it’s hidden. You can turn it back on in Apps."
        }
    }

    func reset() {
        query = ""
        note = nil
    }

    private func rebuild() { search = Search(everything.filter(shown)) }

    private func save(_ value: some Encodable, _ key: String) {
        store.set(try? JSONEncoder().encode(value), forKey: key)
    }
}
