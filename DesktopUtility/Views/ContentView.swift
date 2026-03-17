import SwiftUI

enum Feature: String, CaseIterable, Identifiable {
    case timer = "タイマー"
    case clipboard = "クリップボード"
    case links = "リンク"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .timer: return "timer"
        case .clipboard: return "doc.on.clipboard"
        case .links: return "link"
        }
    }
}

struct ContentView: View {
    @State private var selectedFeature: Feature? = .timer
    @State private var timerVM = TimerViewModel()
    @State private var clipboardVM = ClipboardViewModel()
    @State private var linkVM = LinkShortcutViewModel()
    @AppStorage("windowOpacity") private var opacity: Double = 1.0

    var body: some View {
        NavigationSplitView {
            VStack(spacing: 0) {
                List(Feature.allCases, selection: $selectedFeature) { feature in
                    Label(feature.rawValue, systemImage: feature.systemImage)
                        .tag(feature)
                }

                Divider()

                // 透明度スライダー
                HStack(spacing: 6) {
                    Image(systemName: "circle.lefthalf.filled")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    Slider(value: $opacity, in: 0.2...1.0)
                    Image(systemName: "circle.fill")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
            }
            .navigationSplitViewColumnWidth(min: 160, ideal: 180)
        } detail: {
            switch selectedFeature {
            case .timer:
                TimerView(viewModel: timerVM)
            case .clipboard:
                ClipboardView(viewModel: clipboardVM)
            case .links:
                LinkShortcutListView(viewModel: linkVM)
            case nil:
                Text("左のサイドバーから機能を選択してください")
                    .foregroundStyle(.secondary)
            }
        }
        .background(WindowConfigurator(opacity: opacity))
    }
}
