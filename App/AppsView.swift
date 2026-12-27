import SwiftUI

struct AppsView: View {
    let model: Model
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var link = ""

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField("App name", text: $name).autocorrectionDisabled()
                    TextField("Link (empty: use a shortcut)", text: $link)
                        .textInputAutocapitalization(.never).autocorrectionDisabled().keyboardType(.URL)
                    Button("Add", action: add).disabled(cleanName.isEmpty || (!link.isEmpty && target == nil))
                } header: { Text("Add an app") } footer: {
                    Text(link.isEmpty
                        ? "For an app without a link: in Shortcuts, make a shortcut named “\(cleanName.isEmpty ? "App name" : cleanName)” with the action Open App."
                        : "A link such as myapp:// or https://example.com.")
                }
                if !model.custom.isEmpty {
                    Section("Added by you") {
                        ForEach(model.custom) { t in
                            VStack(alignment: .leading) {
                                Text(t.name)
                                Text(t.url).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                            }
                        }
                        .onDelete { $0.map { model.custom[$0] }.forEach(model.remove) }
                    }
                }
                Section {
                    Text("Action Button: Settings > Action Button > Controls or Shortcut > Kilat")
                    Text("Back Tap: Settings > Accessibility > Touch > Back Tap > Open Kilat")
                    Text("Control Center and Lock Screen: edit them and add Kilat")
                } header: { Text("Open Kilat faster") }
                Section {
                    ForEach(Catalog.all.sorted { $0.name < $1.name }) { t in
                        Toggle(t.name, isOn: Binding { model.shown(t) } set: { model.set(t, shown: $0) }).tint(.green)
                    }
                } header: { Text("Known apps") } footer: { Text("Apps that iOS reports as not installed start turned off.") }
            }
            .navigationTitle("Apps")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }

    private var cleanName: String { name.trimmingCharacters(in: .whitespaces) }

    private var target: String? {
        if link.isEmpty {
            var c = URLComponents(string: "shortcuts://run-shortcut")!
            c.queryItems = [URLQueryItem(name: "name", value: cleanName)]
            return c.string
        }
        let l = link.trimmingCharacters(in: .whitespaces)
        guard let scheme = URL(string: l)?.scheme, !scheme.isEmpty else { return nil }
        return l
    }

    private func add() {
        guard let target else { return }
        model.add(name: cleanName, url: target)
        name = ""
        link = ""
    }
}
