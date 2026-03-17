import SwiftUI

struct ClipboardView: View {
    @Bindable var viewModel: ClipboardViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("クリップボード")
                .font(.title2)
                .fontWeight(.semibold)
                .padding(.horizontal)
                .padding(.top)

            ScrollView {
                VStack(spacing: 10) {
                    ForEach($viewModel.boards) { $board in
                        BoardRow(board: $board) {
                            viewModel.copy(boardID: board.id)
                        } onPaste: {
                            viewModel.paste(boardID: board.id)
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.bottom)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}

private struct BoardRow: View {
    @Binding var board: ClipboardBoard
    let onCopy: () -> Void
    let onPaste: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            TextField("テキストを入力、またはペーストして使用", text: $board.text, axis: .vertical)
                .textFieldStyle(.plain)
                .lineLimit(2...2)
                .padding(8)
                .background(Color(nsColor: .textBackgroundColor))
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .overlay(
                    RoundedRectangle(cornerRadius: 6)
                        .stroke(Color(nsColor: .separatorColor), lineWidth: 1)
                )

            VStack(spacing: 6) {
                Button {
                    onCopy()
                } label: {
                    Label(
                        board.justCopied ? "コピー済" : "コピー",
                        systemImage: board.justCopied ? "checkmark" : "doc.on.doc"
                    )
                    .frame(width: 80)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .disabled(board.text.isEmpty)

                Button {
                    onPaste()
                } label: {
                    Label(
                        board.justPasted ? "完了" : "ペースト",
                        systemImage: board.justPasted ? "checkmark" : "clipboard"
                    )
                    .frame(width: 80)
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
    }
}
