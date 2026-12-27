import AppIntents
import SwiftUI

@main
struct KilatApp: App {
    @State private var model = Model()
    var body: some Scene {
        WindowGroup { LauncherView(model: model).tint(.bolt) }
    }
}

struct KilatShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: OpenKilat(), phrases: ["Open \(.applicationName)"], shortTitle: "Open Kilat", systemImageName: "bolt.fill")
    }
}

extension Color {
    static let bolt = Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(red: 1, green: 0.8, blue: 0.1, alpha: 1) : UIColor(red: 0.52, green: 0.38, blue: 0, alpha: 1) })
    static let boltFill = Color(red: 1, green: 0.8, blue: 0.1)
}
