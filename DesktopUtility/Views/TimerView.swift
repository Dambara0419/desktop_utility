import SwiftUI

struct TimerView: View {
    @Bindable var viewModel: TimerViewModel

    var body: some View {
        VStack(spacing: 24) {
            Text("タイマー")
                .font(.title2)
                .fontWeight(.semibold)

            // Circular progress
            ZStack {
                Circle()
                    .stroke(Color.secondary.opacity(0.2), lineWidth: 12)
                Circle()
                    .trim(from: 0, to: viewModel.progress)
                    .stroke(
                        viewModel.isRunning ? Color.accentColor : Color.secondary,
                        style: StrokeStyle(lineWidth: 12, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.linear(duration: 0.5), value: viewModel.progress)

                Text(viewModel.displayTime)
                    .font(.system(size: 48, weight: .thin, design: .monospaced))
                    .foregroundStyle(viewModel.isRunning ? .primary : .secondary)
            }
            .frame(width: 200, height: 200)

            // Manual input (only when idle)
            if viewModel.isIdle {
                HStack(spacing: 8) {
                    TextField("分", text: $viewModel.inputMinutes)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 60)
                        .multilineTextAlignment(.center)
                    Text("分")
                    TextField("秒", text: $viewModel.inputSeconds)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 60)
                        .multilineTextAlignment(.center)
                    Text("秒")
                }
            }

            // Controls
            HStack(spacing: 16) {
                if viewModel.isIdle {
                    Button("開始") { viewModel.start() }
                        .buttonStyle(.borderedProminent)
                } else if viewModel.isRunning {
                    Button("一時停止") { viewModel.pause() }
                        .buttonStyle(.bordered)
                    Button("リセット") { viewModel.reset() }
                        .buttonStyle(.bordered)
                } else if viewModel.isPaused {
                    Button("再開") { viewModel.resume() }
                        .buttonStyle(.borderedProminent)
                    Button("リセット") { viewModel.reset() }
                        .buttonStyle(.bordered)
                }
            }

            // Presets
            VStack(alignment: .leading, spacing: 8) {
                Text("プリセット")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 8) {
                    ForEach(viewModel.presets) { preset in
                        Button(preset.label) {
                            viewModel.applyPreset(preset)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                }
            }
        }
        .padding(32)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
