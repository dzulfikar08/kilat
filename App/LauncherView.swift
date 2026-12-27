import SwiftUI

/// The field sits on the keyboard and the best result right above it, near the thumb.
struct LauncherView: View {
    @Bindable var model: Model
    @State private var managing = false
    @Environment(\.scenePhase) private var phase

    var body: some View {
        let rows = model.rows
        ScrollView {
            LazyVStack(spacing: 2) {
                ForEach(rows.reversed()) { row in
                    Button { model.run(row) } label: { RowView(row: row, best: row.id == rows.first?.id) }
                        .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .defaultScrollAnchor(.bottom)
        .id(model.query)
        .scrollDismissesKeyboard(.never)
        .safeAreaInset(edge: .bottom, spacing: 0) { bar(rows) }
        .background(Color(.systemBackground))
        .sheet(isPresented: $managing) { AppsView(model: model) }
        .onChange(of: phase) { _, now in
            if now == .background { model.reset() }
            if now == .active { model.detect() }
        }
        .onOpenURL { _ in managing = false }
    }

    private func bar(_ rows: [Row]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            if let note = model.note {
                Text(note).font(.footnote).foregroundStyle(.secondary).padding(.horizontal, 4)
            }
            HStack(spacing: 8) {
                QueryField(text: $model.query, focused: !managing) {
                    if let first = rows.first { model.run(first) }
                }
                .padding(.horizontal, 16)
                .frame(height: 50)
                .background(Color(.secondarySystemBackground), in: .capsule)
                Button { managing = true } label: {
                    Image(systemName: "square.grid.2x2").font(.title3).frame(width: 50, height: 50)
                        .background(Color(.secondarySystemBackground), in: .circle)
                }
                .accessibilityLabel("Apps")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }
}

struct RowView: View {
    let row: Row
    let best: Bool

    var body: some View {
        HStack(spacing: 12) {
            Text(row.badge)
                .font(.headline)
                .frame(width: 34, height: 34)
                .background(best ? Color.black.opacity(0.12) : Color(.secondarySystemBackground), in: .rect(cornerRadius: 9))
                .accessibilityHidden(true)
            Text(row.title).font(.body.weight(best ? .semibold : .regular)).lineLimit(1)
            Spacer(minLength: 8)
            if !row.detail.isEmpty {
                Text(row.detail).font(.subheadline).lineLimit(1).opacity(0.65)
            }
        }
        .foregroundStyle(best ? Color.black : Color.primary)
        .padding(.horizontal, 10)
        .frame(minHeight: 50)
        .background(best ? Color.boltFill : .clear, in: .rect(cornerRadius: 14))
        .contentShape(.rect)
    }
}

/// UITextField, because it can take the keyboard the moment it is in the window.
struct QueryField: UIViewRepresentable {
    @Binding var text: String
    let focused: Bool
    let go: () -> Void

    final class Field: UITextField {
        var wanted = true
        override func didMoveToWindow() {
            super.didMoveToWindow()
            if window != nil, wanted { becomeFirstResponder() }
        }
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: QueryField
        weak var field: Field?
        init(_ parent: QueryField) { self.parent = parent }

        @objc func changed(_ f: UITextField) { parent.text = f.text ?? "" }
        @objc func active() {
            if let field, field.wanted { field.becomeFirstResponder() }
        }
        func textFieldShouldReturn(_ f: UITextField) -> Bool {
            parent.go()
            return false
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> Field {
        let f = Field()
        f.placeholder = "Type to open"
        f.font = .preferredFont(forTextStyle: .title3)
        f.adjustsFontForContentSizeCategory = true
        f.autocorrectionType = .no
        f.autocapitalizationType = .none
        f.spellCheckingType = .no
        f.smartDashesType = .no
        f.smartQuotesType = .no
        f.inlinePredictionType = .no
        f.returnKeyType = .go
        f.clearButtonMode = .whileEditing
        f.accessibilityIdentifier = "query"
        f.delegate = context.coordinator
        f.setContentHuggingPriority(.defaultLow, for: .horizontal)
        f.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        context.coordinator.field = f
        f.addTarget(context.coordinator, action: #selector(Coordinator.changed), for: .editingChanged)
        NotificationCenter.default.addObserver(context.coordinator, selector: #selector(Coordinator.active),
                                               name: UIApplication.didBecomeActiveNotification, object: nil)
        return f
    }

    func updateUIView(_ f: Field, context: Context) {
        context.coordinator.parent = self
        if f.text != text { f.text = text }
        if focused, !f.wanted { Task { @MainActor in f.becomeFirstResponder() } }
        f.wanted = focused
    }
}
