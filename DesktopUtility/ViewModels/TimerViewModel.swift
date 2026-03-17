import Foundation
import Observation

@Observable
@MainActor
final class TimerViewModel {
    var totalSeconds: Int = 300
    var remainingSeconds: Int = 300
    var isRunning: Bool = false
    var isPaused: Bool = false
    var inputMinutes: String = "5"
    var inputSeconds: String = "0"
    var presets: [TimerPreset] = TimerPreset.defaults

    private var timer: Timer?

    var displayTime: String {
        let m = remainingSeconds / 60
        let s = remainingSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    var progress: Double {
        guard totalSeconds > 0 else { return 0 }
        return Double(totalSeconds - remainingSeconds) / Double(totalSeconds)
    }

    var isIdle: Bool { !isRunning && !isPaused }

    func start() {
        applyManualInput()
        guard totalSeconds > 0 else { return }
        remainingSeconds = totalSeconds
        isRunning = true
        isPaused = false
        NotificationService.shared.requestAuthorization()
        scheduleTimer()
    }

    func pause() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isPaused = true
    }

    func resume() {
        isRunning = true
        isPaused = false
        scheduleTimer()
    }

    func reset() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isPaused = false
        remainingSeconds = totalSeconds
    }

    func applyPreset(_ preset: TimerPreset) {
        reset()
        totalSeconds = preset.totalSeconds
        remainingSeconds = preset.totalSeconds
        inputMinutes = String(preset.totalSeconds / 60)
        inputSeconds = String(preset.totalSeconds % 60)
    }

    func applyManualInput() {
        let m = Int(inputMinutes) ?? 0
        let s = Int(inputSeconds) ?? 0
        totalSeconds = m * 60 + s
        remainingSeconds = totalSeconds
    }

    private func scheduleTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
    }

    private func tick() {
        guard remainingSeconds > 0 else { return }
        remainingSeconds -= 1
        if remainingSeconds == 0 {
            timer?.invalidate()
            timer = nil
            isRunning = false
            isPaused = false
            NotificationService.shared.scheduleTimerCompletion(label: currentLabel())
        }
    }

    private func currentLabel() -> String {
        if let preset = presets.first(where: { $0.totalSeconds == totalSeconds }) {
            return preset.label
        }
        let m = totalSeconds / 60
        let s = totalSeconds % 60
        return s == 0 ? "\(m)分" : "\(m)分\(s)秒"
    }
}
