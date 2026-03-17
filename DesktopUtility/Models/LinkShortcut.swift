import Foundation

struct LinkShortcut: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var urlString: String

    init(id: UUID = UUID(), title: String, urlString: String) {
        self.id = id
        self.title = title
        self.urlString = urlString
    }

    var url: URL? {
        URL(string: urlString)
    }
}
