import SwiftUI

// 見取り算の題目を大きく和風に見せる縦列表示。
// 各項を右揃えで並べ、加算は朱・減算は藍で符号を色分けする。
struct AnzanColumn: View {
    let terms: [Int]
    var fontSize: CGFloat = 40

    var body: some View {
        VStack(alignment: .trailing, spacing: fontSize * 0.16) {
            ForEach(Array(terms.enumerated()), id: \.offset) { i, v in
                row(index: i, value: v)
            }
            RoundedRectangle(cornerRadius: 1.5)
                .fill(DojoTheme.ink.opacity(0.7))
                .frame(height: 3)
                .padding(.top, fontSize * 0.1)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
        .padding(.vertical, fontSize * 0.5)
        .padding(.horizontal, fontSize * 0.7)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(DojoTheme.washi.opacity(0.55))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(DojoTheme.gold.opacity(0.35), lineWidth: 1)
                )
        )
    }

    @ViewBuilder
    private func row(index: Int, value: Int) -> some View {
        let isFirst = index == 0
        let isMinus = value < 0
        HStack(alignment: .firstTextBaseline, spacing: fontSize * 0.18) {
            if !isFirst {
                Text(isMinus ? "−" : "＋")
                    .font(.system(size: fontSize * 0.7, weight: .bold, design: .rounded))
                    .foregroundColor(isMinus ? DojoTheme.indigo : DojoTheme.vermillion)
            }
            Text("\(abs(value))")
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(DojoTheme.ink)
                .kerning(1)
        }
    }
}
