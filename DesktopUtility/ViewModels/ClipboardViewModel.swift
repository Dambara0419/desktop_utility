import AppKit
import Observation

struct ClipboardBoard: Identifiable {
    var id: UUID = UUID()
    var text: String = ""
    var justCopied: Bool = false
    var justPasted: Bool = false
}

@Observable
@MainActor
final class ClipboardViewModel {
    var boards: [ClipboardBoard] = (0..<5).map { _ in ClipboardBoard() }

    // コピー: このボードの内容をシステムクリップボードへ
    func copy(boardID: UUID) {
        guard let idx = boards.firstIndex(where: { $0.id == boardID }) else { return }
        let text = boards[idx].text
        guard !text.isEmpty else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
        boards[idx].justCopied = true
        Task {
            try? await Task.sleep(for: .seconds(2))
            boards[idx].justCopied = false
        }
    }

    // ペースト: システムクリップボードの内容をこのボードへ
    func paste(boardID: UUID) {
        guard let idx = boards.firstIndex(where: { $0.id == boardID }) else { return }
        guard let text = NSPasteboard.general.string(forType: .string) else { return }
        boards[idx].text = text
        boards[idx].justPasted = true
        Task {
            try? await Task.sleep(for: .seconds(2))
            boards[idx].justPasted = false
        }
    }
}
