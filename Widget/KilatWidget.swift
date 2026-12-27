import AppIntents
import SwiftUI
import WidgetKit

@main
struct KilatWidgets: WidgetBundle {
    var body: some Widget {
        LockWidget()
        KilatControl()
    }
}

struct KilatControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.joyodigitama.kilat.open") {
            ControlWidgetButton(action: OpenKilat()) { Label("Kilat", systemImage: "bolt.fill") }
        }
        .displayName("Kilat")
        .description("Type a few letters, open an app.")
    }
}

struct LockWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "lock", provider: Still()) { _ in
            ZStack {
                AccessoryWidgetBackground()
                Image(systemName: "bolt.fill").font(.title2)
            }
            .containerBackground(.clear, for: .widget)
            .accessibilityLabel("Open Kilat")
        }
        .configurationDisplayName("Kilat")
        .description("Opens Kilat from the Lock Screen.")
        .supportedFamilies([.accessoryCircular])
    }
}

struct Moment: TimelineEntry { let date = Date() }

struct Still: TimelineProvider {
    func placeholder(in context: Context) -> Moment { Moment() }
    func getSnapshot(in context: Context, completion: @escaping (Moment) -> Void) { completion(Moment()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Moment>) -> Void) {
        completion(Timeline(entries: [Moment()], policy: .never))
    }
}
