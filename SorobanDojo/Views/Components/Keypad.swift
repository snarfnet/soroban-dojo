import SwiftUI

// 数字入力用のテンキー。
struct Keypad: View {
    @Binding var text: String
    var maxDigits: Int = 9
    var onSubmit: () -> Void

    private let keys: [[String]] = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        ["C", "0", "←"]
    ]

    var body: some View {
        VStack(spacing: 10) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 10) {
                    ForEach(row, id: \.self) { key in
                        Button {
                            tap(key)
                        } label: {
                            Text(key)
                                .font(.system(size: 26, weight: .semibold, design: .rounded))
                                .foregroundColor(DojoTheme.ink)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(DojoTheme.washi)
                                        .shadow(color: DojoTheme.ink.opacity(0.10), radius: 3, y: 2)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(DojoTheme.ink.opacity(0.12), lineWidth: 1)
                                )
                        }
                    }
                }
            }
            Button(action: onSubmit) {
                L10nText("common.answer")
            }
            .buttonStyle(SealButtonStyle())
        }
    }

    private func tap(_ key: String) {
        let gen = UIImpactFeedbackGenerator(style: .light)
        gen.impactOccurred()
        switch key {
        case "C":
            text = ""
        case "←":
            if !text.isEmpty { text.removeLast() }
        default:
            if text.count < maxDigits {
                if text == "0" { text = key } else { text += key }
            }
        }
    }
}
