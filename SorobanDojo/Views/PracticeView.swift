import SwiftUI
import SpriteKit

struct PracticeView: View {
    @EnvironmentObject var loc: LocalizationManager
    @StateObject private var state = SorobanState()

    var body: some View {
        ZStack {
            WashiBackground()
            VStack(spacing: 0) {
                // 現在値の表示
                HStack {
                    L10nText("menu.practice")
                        .font(DojoTheme.heading)
                        .foregroundColor(DojoTheme.ink)
                    Spacer()
                    Text(state.displayValue)
                        .font(DojoTheme.mono)
                        .foregroundColor(DojoTheme.vermillion)
                        .contentTransition(.numericText())
                        .animation(.snappy, value: state.displayValue)
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)

                GeometryReader { geo in
                    SpriteView(scene: makeScene(size: geo.size), options: [.ignoresSiblingOrder])
                        .background(Color.clear)
                }

                Button {
                    NotificationCenter.default.post(name: .sorobanReset, object: nil)
                } label: {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                        L10nText("common.clear")
                    }
                }
                .buttonStyle(SealButtonStyle())
                .padding(20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func makeScene(size: CGSize) -> SorobanScene {
        let scene = SorobanScene(size: size)
        scene.scaleMode = .resizeFill
        scene.sorobanState = state
        return scene
    }
}
