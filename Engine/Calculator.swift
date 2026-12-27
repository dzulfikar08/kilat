import Foundation

/// Small arithmetic: + - * / ^ ( ) and % ("20%" is 0.2, "50+10%" is 55).
struct Calculator {
    private var s: [Character]
    private var i = 0

    /// nil unless the whole text is a sum with at least one operator.
    static func evaluate(_ text: String, decimal: Character = Locale.current.decimalSeparator?.first ?? ".") -> Double? {
        let clean = normalize(text, decimal: decimal)
        guard clean.contains(where: \.isNumber), clean.dropFirst().contains(where: { "+-*/^%".contains($0) }) else { return nil }
        var c = Calculator(s: Array(clean))
        guard let v = c.sum(), c.i == c.s.count, v.isFinite else { return nil }
        return v
    }

    static func format(_ v: Double, locale: Locale = .current) -> String {
        v.formatted(.number.precision(.significantDigits(1...12)).grouping(.automatic).locale(locale))
    }

    /// Without grouping, so it can be pasted into a number field.
    static func plain(_ v: Double, locale: Locale = .current) -> String {
        v.formatted(.number.precision(.significantDigits(1...12)).grouping(.never).locale(locale))
    }

    /// The separator that isn't the decimal one groups only when exactly three digits follow; else it is a decimal point too.
    private static func normalize(_ text: String, decimal: Character) -> String {
        let c = Array(text.filter { !$0.isWhitespace })
        var out = ""
        for (n, ch) in c.enumerated() {
            switch ch {
            case "×", "x", "X": out.append("*")
            case "÷", ":": out.append("/")
            case "−", "–": out.append("-")
            case ".", ",":
                let digits = c[(n + 1)...].prefix { $0.isNumber }.count
                let groups = ch != decimal && digits == 3 && n > 0 && c[n - 1].isNumber
                if !groups { out.append(".") }
            default: out.append(ch)
            }
        }
        return out
    }

    private init(s: [Character]) { self.s = s }
    private var peek: Character? { i < s.count ? s[i] : nil }
    private mutating func take(_ c: Character) -> Bool {
        guard peek == c else { return false }
        i += 1
        return true
    }

    private mutating func sum() -> Double? {
        guard var v = product()?.value else { return nil }
        while let op = peek, op == "+" || op == "-" {
            i += 1
            guard let r = product() else { return nil }
            let amount = r.percent ? v * r.value : r.value
            v = op == "+" ? v + amount : v - amount
        }
        return v
    }

    private mutating func product() -> (value: Double, percent: Bool)? {
        guard var v = power() else { return nil }
        while let op = peek, op == "*" || op == "/" {
            i += 1
            guard let r = power() else { return nil }
            v = (op == "*" ? v.value * r.value : v.value / r.value, false)
        }
        return v
    }

    private mutating func power() -> (value: Double, percent: Bool)? {
        if take("-") { return power().map { (-$0.value, $0.percent) } }
        guard var v = atom() else { return nil }
        var percent = false
        while take("%") { v /= 100; percent = true }
        if take("^") {
            guard let r = power() else { return nil }
            return (pow(v, r.value), false)
        }
        return (v, percent)
    }

    private mutating func atom() -> Double? {
        if take("(") {
            guard let v = sum(), take(")") else { return nil }
            return v
        }
        let start = i
        while let c = peek, c.isASCII, c.isNumber || c == "." { i += 1 }
        return i > start ? Double(String(s[start..<i])) : nil
    }
}
