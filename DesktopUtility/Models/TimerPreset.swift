import Foundation

struct TimerPreset: Codable, Identifiable, Hashable {
    var id: UUID
    var label: String
    var totalSeconds: Int

    init(id: UUID = UUID(), label: String, totalSeconds: Int) {
        self.id = id
        self.label = label
        self.totalSeconds = totalSeconds
    }

    static let defaults: [TimerPreset] = [
        TimerPreset(label: "1分", totalSeconds: 60),
        TimerPreset(label: "5分", totalSeconds: 300),
        TimerPreset(label: "10分", totalSeconds: 600),
        TimerPreset(label: "25分", totalSeconds: 1500),
    ]
}
