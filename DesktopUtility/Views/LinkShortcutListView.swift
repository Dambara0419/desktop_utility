import SwiftUI

struct LinkShortcutListView: View {
    @Bindable var viewModel: LinkShortcutViewModel

    let columns = [GridItem(.adaptive(minimum: 100, maximum: 120), spacing: 16)]

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("リンクショートカット")
                    .font(.title2)
                    .fontWeight(.semibold)
                Spacer()
                Button {
                    viewModel.startEditing()
                } label: {
                    Label("追加", systemImage: "plus")
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            .padding()

            Divider()

            if viewModel.shortcuts.isEmpty {
                Spacer()
                Text("リンクがありません。「追加」ボタンで登録してください。")
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
                Spacer()
            } else {
                ScrollView {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(viewModel.shortcuts) { shortcut in
                            AppTile(shortcut: shortcut) {
                                viewModel.openInBrowser(shortcut)
                            } onEdit: {
                                viewModel.startEditing(shortcut)
                            } onDelete: {
                                if let idx = viewModel.shortcuts.firstIndex(where: { $0.id == shortcut.id }) {
                                    viewModel.delete(at: IndexSet(integer: idx))
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $viewModel.isShowingEditor) {
            LinkShortcutEditView(
                shortcut: viewModel.editingShortcut ?? LinkShortcut(title: "", urlString: ""),
                onCommit: { viewModel.commitEdit($0) },
                onCancel: { viewModel.cancelEdit() }
            )
        }
    }
}

private struct AppTile: View {
    let shortcut: LinkShortcut
    let onOpen: () -> Void
    let onEdit: () -> Void
    let onDelete: () -> Void

    @State private var isHovering = false

    private var faviconURL: URL? {
        guard let host = shortcut.url.flatMap({ URLComponents(url: $0, resolvingAgainstBaseURL: false) }),
              let scheme = host.scheme, let h = host.host else { return nil }
        return URL(string: "\(scheme)://\(h)/favicon.ico")
    }

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(nsColor: .controlBackgroundColor))
                    .shadow(color: .black.opacity(isHovering ? 0.18 : 0.08), radius: isHovering ? 8 : 4, y: 2)

                AsyncImage(url: faviconURL) { image in
                    image.resizable().scaledToFit().padding(14)
                } placeholder: {
                    Image(systemName: "globe")
                        .font(.system(size: 32))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 72, height: 72)
            .scaleEffect(isHovering ? 1.06 : 1.0)
            .animation(.spring(duration: 0.2), value: isHovering)

            Text(shortcut.title)
                .font(.caption)
                .fontWeight(.medium)
                .lineLimit(2)
                .multilineTextAlignment(.center)
        }
        .frame(width: 100)
        .contentShape(Rectangle())
        .onHover { isHovering = $0 }
        .onTapGesture { onOpen() }
        .contextMenu {
            Button("ブラウザで開く") { onOpen() }
            Button("編集") { onEdit() }
            Divider()
            Button("削除", role: .destructive) { onDelete() }
        }
    }
}
