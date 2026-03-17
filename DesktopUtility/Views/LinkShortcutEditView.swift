import SwiftUI

struct LinkShortcutEditView: View {
    @State private var title: String
    @State private var urlString: String
    let originalID: UUID
    let onCommit: (LinkShortcut) -> Void
    let onCancel: () -> Void

    init(shortcut: LinkShortcut, onCommit: @escaping (LinkShortcut) -> Void, onCancel: @escaping () -> Void) {
        _title = State(initialValue: shortcut.title)
        _urlString = State(initialValue: shortcut.urlString)
        originalID = shortcut.id
        self.onCommit = onCommit
        self.onCancel = onCancel
    }

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        URL(string: urlString) != nil
    }

    var body: some View {
        VStack(spacing: 20) {
            Text(title.isEmpty ? "リンクを追加" : "リンクを編集")
                .font(.title3)
                .fontWeight(.semibold)

            Form {
                TextField("タイトル", text: $title)
                TextField("URL", text: $urlString)
                    .textContentType(.URL)
            }
            .formStyle(.grouped)

            HStack {
                Button("キャンセル") { onCancel() }
                    .keyboardShortcut(.escape, modifiers: [])
                Spacer()
                Button("保存") {
                    onCommit(LinkShortcut(id: originalID, title: title, urlString: urlString))
                }
                .buttonStyle(.borderedProminent)
                .disabled(!isValid)
                .keyboardShortcut(.return, modifiers: [])
            }
        }
        .padding(24)
        .frame(width: 400)
    }
}
