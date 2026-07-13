import SwiftUI
import SpriteKit

struct PracticeView: View {
    @EnvironmentObject var loc: LocalizationManager
    @StateObject private var state = SorobanState()
    @State private var scene: SorobanScene?
    @State private var sceneSize: CGSize = .zero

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
                .padding(.vertical, 6)

                GeometryReader { geo in
                    SpriteView(scene: sceneFor(size: geo.size), options: [.ignoresSiblingOrder])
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
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { OrientationManager.lock(.landscape) }
        .onDisappear { OrientationManager.lock(.portrait) }
    }

    // 端末の向きが変わってサイズが変化したときだけ盤面を作り直す。
    // 珠を弾くたびの再評価で盤がリセットされないよう、同じサイズなら使い回す。
    private func sceneFor(size: CGSize) -> SorobanScene {
        if let scene, sceneSize == size { return scene }
        let newScene = SorobanScene(size: size)
        newScene.scaleMode = .resizeFill
        newScene.sorobanState = state
        DispatchQueue.main.async {
            self.scene = newScene
            self.sceneSize = size
        }
        return newScene
    }
}
