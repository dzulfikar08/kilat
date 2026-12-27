import AppIntents

/// What the Action Button, Back Tap and the control run. In the app and the extension.
struct OpenKilat: AppIntent {
    static let title: LocalizedStringResource = "Open Kilat"
    static let description = IntentDescription("Opens Kilat with the keyboard ready.")
    static let openAppWhenRun = true
    func perform() async throws -> some IntentResult { .result() }
}
