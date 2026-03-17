import AppKit
import Observation

@Observable
@MainActor
final class LinkShortcutViewModel {
    var shortcuts: [LinkShortcut] = []
    var isShowingEditor: Bool = false
    var editingShortcut: LinkShortcut? = nil

    private let persistence = PersistenceService.shared
    private let filename = "link_shortcuts.json"

    init() {
        load()
    }

    func load() {
        shortcuts = persistence.load([LinkShortcut].self, filename: filename) ?? []
    }

    private func save() {
        persistence.save(shortcuts, filename: filename)
    }

    func add(_ shortcut: LinkShortcut) {
        shortcuts.append(shortcut)
        save()
    }

    func update(_ shortcut: LinkShortcut) {
        if let idx = shortcuts.firstIndex(where: { $0.id == shortcut.id }) {
            shortcuts[idx] = shortcut
            save()
        }
    }

    func delete(at offsets: IndexSet) {
        shortcuts.remove(atOffsets: offsets)
        save()
    }

    func openInBrowser(_ shortcut: LinkShortcut) {
        guard let url = shortcut.url else { return }
        NSWorkspace.shared.open(url)
    }

    func startEditing(_ shortcut: LinkShortcut? = nil) {
        editingShortcut = shortcut
        isShowingEditor = true
    }

    func commitEdit(_ shortcut: LinkShortcut) {
        if shortcuts.contains(where: { $0.id == shortcut.id }) {
            update(shortcut)
        } else {
            add(shortcut)
        }
        isShowingEditor = false
        editingShortcut = nil
    }

    func cancelEdit() {
        isShowingEditor = false
        editingShortcut = nil
    }
}
