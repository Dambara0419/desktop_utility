import SwiftUI

struct MenuBarView: View {
    @State private var selectedFeature: Feature = .timer
    @State private var timerVM = TimerViewModel()
    @State private var clipboardVM = ClipboardViewModel()
    @State private var linkVM = LinkShortcutViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // タブ切り替え
            Picker("", selection: $selectedFeature) {
                ForEach(Feature.allCases) { feature in
                    Label(feature.rawValue, systemImage: feature.systemImage)
                        .tag(feature)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            Divider()

            // コンテンツ
            Group {
                switch selectedFeature {
                case .timer:
                    CompactTimerView(viewModel: timerVM)
                case .clipboard:
                    CompactClipboardView(viewModel: clipboardVM)
                case .links:
                    CompactLinkView(viewModel: linkVM)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .frame(width: 340)
        .background(WindowLevelConfigurator())
    }
}

// MARK: - Compact Timer

private struct CompactTimerView: View {
    @Bindable var viewModel: TimerViewModel

    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 8)
                Circle()
                    .trim(from: 0, to: viewModel.progress)
                    .stroke(viewModel.isRunning ? Color.accentColor : .secondary,
                            style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.5), value: viewModel.progress)
                Text(viewModel.displayTime)
                    .font(.system(size: 28, weight: .thin, design: .monospaced))
            }
            .frame(width: 110, height: 110)

            HStack(spacing: 8) {
                if viewModel.isIdle {
                    Button("開始") { viewModel.start() }.buttonStyle(.borderedProminent)
                } else if viewModel.isRunning {
                    Button("一時停止") { viewModel.pause() }.buttonStyle(.bordered)
                    Button("リセット") { viewModel.reset() }.buttonStyle(.bordered)
                } else {
                    Button("再開") { viewModel.resume() }.buttonStyle(.borderedProminent)
                    Button("リセット") { viewModel.reset() }.buttonStyle(.bordered)
                }
            }
            .controlSize(.small)

            HStack(spacing: 6) {
                ForEach(viewModel.presets) { preset in
                    Button(preset.label) { viewModel.applyPreset(preset) }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                }
            }
        }
        .padding(16)
    }
}

// MARK: - Compact Clipboard

private struct CompactClipboardView: View {
    var viewModel: ClipboardViewModel

    var body: some View {
        VStack(spacing: 8) {
            ForEach(viewModel.boards.prefix(3).map({ $0 }), id: \.id) { board in
                HStack(spacing: 8) {
                    let idx = viewModel.boards.firstIndex(where: { $0.id == board.id })!
                    TextField("", text: Binding(
                        get: { viewModel.boards[idx].text },
                        set: { viewModel.boards[idx].text = $0 }
                    ))
                        .textFieldStyle(.plain)
                        .padding(6)
                        .background(Color(nsColor: .textBackgroundColor))
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                        .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color(nsColor: .separatorColor), lineWidth: 1))

                    Button {
                        viewModel.copy(boardID: board.id)
                    } label: {
                        Image(systemName: viewModel.boards[idx].justCopied ? "checkmark" : "doc.on.doc")
                    }
                    .buttonStyle(.borderless)
                    .frame(width: 20)

                    Button {
                        viewModel.paste(boardID: board.id)
                    } label: {
                        Image(systemName: viewModel.boards[idx].justPasted ? "checkmark" : "clipboard")
                    }
                    .buttonStyle(.borderless)
                    .frame(width: 20)
                }
            }
        }
        .padding(12)
    }
}

// MARK: - Compact Links

private struct CompactLinkView: View {
    @Bindable var viewModel: LinkShortcutViewModel

    let columns = [GridItem(.adaptive(minimum: 72, maximum: 80), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(viewModel.shortcuts) { shortcut in
                    CompactTile(shortcut: shortcut) {
                        viewModel.openInBrowser(shortcut)
                    }
                }

                // 追加ボタン
                Button {
                    viewModel.startEditing()
                } label: {
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.secondary.opacity(0.12))
                            .frame(width: 52, height: 52)
                            .overlay(Image(systemName: "plus").foregroundStyle(.secondary))
                        Text("追加")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(12)
        }
        .frame(maxHeight: 200)
        .sheet(isPresented: $viewModel.isShowingEditor) {
            LinkShortcutEditView(
                shortcut: viewModel.editingShortcut ?? LinkShortcut(title: "", urlString: ""),
                onCommit: { viewModel.commitEdit($0) },
                onCancel: { viewModel.cancelEdit() }
            )
        }
    }
}

private struct CompactTile: View {
    let shortcut: LinkShortcut
    let onOpen: () -> Void
    @State private var isHovering = false

    private var faviconURL: URL? {
        guard let comps = shortcut.url.flatMap({ URLComponents(url: $0, resolvingAgainstBaseURL: false) }),
              let scheme = comps.scheme, let host = comps.host else { return nil }
        return URL(string: "\(scheme)://\(host)/favicon.ico")
    }

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(nsColor: .controlBackgroundColor))
                    .shadow(color: .black.opacity(isHovering ? 0.15 : 0.07), radius: isHovering ? 6 : 3, y: 1)
                AsyncImage(url: faviconURL) { image in
                    image.resizable().scaledToFit().padding(10)
                } placeholder: {
                    Image(systemName: "globe").foregroundStyle(.secondary)
                }
            }
            .frame(width: 52, height: 52)
            .scaleEffect(isHovering ? 1.07 : 1.0)
            .animation(.spring(duration: 0.18), value: isHovering)

            Text(shortcut.title)
                .font(.caption2)
                .lineLimit(1)
        }
        .onHover { isHovering = $0 }
        .onTapGesture { onOpen() }
    }
}

// MARK: - Window Level (最前面)

private struct WindowLevelConfigurator: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async {
            guard let window = view.window else { return }
            window.level = .floating
        }
        return view
    }
    func updateNSView(_ nsView: NSView, context: Context) {}
}
