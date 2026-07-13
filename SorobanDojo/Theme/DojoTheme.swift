import SwiftUI

enum DojoTheme {
    // 和紙 washi paper background
    static let washi = Color(red: 0.96, green: 0.93, blue: 0.86)
    static let washiDeep = Color(red: 0.92, green: 0.88, blue: 0.79)
    // 墨 ink
    static let ink = Color(red: 0.13, green: 0.12, blue: 0.11)
    static let inkSoft = Color(red: 0.30, green: 0.28, blue: 0.25)
    // 朱 vermillion seal
    static let vermillion = Color(red: 0.78, green: 0.22, blue: 0.16)
    static let vermillionDeep = Color(red: 0.62, green: 0.16, blue: 0.12)
    // 金 gold accent
    static let gold = Color(red: 0.72, green: 0.56, blue: 0.24)
    // 藍 indigo (correct)
    static let indigo = Color(red: 0.16, green: 0.30, blue: 0.42)
    // 抹茶 matcha (positive)
    static let matcha = Color(red: 0.42, green: 0.50, blue: 0.28)

    static let title = Font.system(size: 30, weight: .bold, design: .serif)
    static let heading = Font.system(size: 22, weight: .bold, design: .serif)
    static let body = Font.system(size: 17, weight: .regular, design: .serif)
    static let numberBig = Font.system(size: 80, weight: .bold, design: .rounded)
    static let mono = Font.system(size: 44, weight: .semibold, design: .monospaced)
}

// 和紙テクスチャ風の背景。青海波と淡いにじみで和の雰囲気を出す。
struct WashiBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [DojoTheme.washi, DojoTheme.washiDeep],
                startPoint: .top,
                endPoint: .bottom
            )
            // 青海波（せいがいは）の同心円を下側に敷く
            Canvas { ctx, size in
                let step = size.width / 7.0            // 波1つの幅
                let rows = Int(size.height / (step * 0.5)) + 2
                let cols = Int(size.width / step) + 2
                let arcCount = 3
                for row in 0..<rows {
                    for col in -1..<cols {
                        let offsetX = (row % 2 == 0) ? 0 : step / 2
                        let cx = Double(col) * step + offsetX
                        let cy = Double(row) * step * 0.5
                        // 画面下ほど濃く、上は消す
                        let depth = cy / size.height
                        let baseA = max(0, depth - 0.15) * 0.06
                        if baseA <= 0 { continue }
                        for a in 0..<arcCount {
                            let r = step * 0.5 * (Double(a + 1) / Double(arcCount))
                            var path = Path()
                            path.addArc(center: CGPoint(x: cx, y: cy),
                                        radius: r,
                                        startAngle: .degrees(180),
                                        endAngle: .degrees(360),
                                        clockwise: false)
                            ctx.stroke(path,
                                       with: .color(DojoTheme.indigo.opacity(baseA)),
                                       lineWidth: 1.1)
                        }
                    }
                }
            }
            // 和紙の斑点テクスチャ
            Canvas { ctx, size in
                var seed: UInt64 = 20260713
                func rnd() -> Double {
                    seed = seed &* 6364136223846793005 &+ 1442695040888963407
                    return Double(seed >> 33) / Double(UInt64(1) << 31)
                }
                for _ in 0..<520 {
                    let x = rnd() * size.width
                    let y = rnd() * size.height
                    let r = 0.4 + rnd() * 0.9
                    let a = 0.02 + rnd() * 0.04
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: x, y: y, width: r, height: r)),
                        with: .color(DojoTheme.ink.opacity(a))
                    )
                }
            }
            // 四隅を落とす淡いにじみ（周辺減光）
            RadialGradient(
                colors: [Color.clear, DojoTheme.ink.opacity(0.06)],
                center: .center,
                startRadius: 220,
                endRadius: 620
            )
        }
        .ignoresSafeArea()
    }
}

// 朱印風のボタンスタイル
struct SealButtonStyle: ButtonStyle {
    var fill: Color = DojoTheme.vermillion
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DojoTheme.heading)
            .foregroundColor(DojoTheme.washi)
            .padding(.vertical, 14)
            .padding(.horizontal, 24)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(fill)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(DojoTheme.washi.opacity(0.35), lineWidth: 1.5)
                            .padding(4)
                    )
            )
            .opacity(configuration.isPressed ? 0.82 : 1.0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1.0)
    }
}

// 枠付きの和カード
struct WashiCard<Content: View>: View {
    let content: () -> Content
    init(@ViewBuilder content: @escaping () -> Content) { self.content = content }
    var body: some View {
        content()
            .padding(18)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(DojoTheme.washi)
                    .shadow(color: DojoTheme.ink.opacity(0.12), radius: 6, x: 0, y: 3)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(DojoTheme.ink.opacity(0.15), lineWidth: 1)
            )
    }
}
