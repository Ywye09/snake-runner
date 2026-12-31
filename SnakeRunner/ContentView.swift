import SwiftUI
import SpriteKit

/// 主界面：SpriteKit 游戏画面 + SwiftUI 的分数、开始/结束界面。
/// 手势、方向键、屏幕按钮都从这里把操作传给 GameScene。
struct ContentView: View {
    @StateObject private var gameState = GameState()

    /// 游戏场景只建一次，避免每次界面刷新都重建。
    @State private var scene: GameScene?

    var body: some View {
        ZStack {
            // 游戏画面。
            if let scene {
                SpriteView(scene: scene)
                    .ignoresSafeArea()
                    // 滑动手势：左右换道，上跳，下滑行。
                    .gesture(
                        DragGesture(minimumDistance: 20)
                            .onEnded { value in
                                handleSwipe(value.translation)
                            }
                    )
            } else {
                Color(red: 0.07, green: 0.16, blue: 0.10)
                    .ignoresSafeArea()
            }

            // 顶部 HUD：分数 + 最高分。
            VStack {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("分数 \(gameState.score)")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.white)
                        Text("最高分 \(gameState.bestScore)")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    Spacer()
                }
                .padding()
                Spacer()

                // 底部屏幕按钮：在真机上没有键盘时也能玩。
                if gameState.phase == .playing {
                    HStack(spacing: 16) {
                        controlButton("◀") { scene?.moveLeft() }
                        controlButton("跳") { scene?.jump() }
                        controlButton("滑") { scene?.slide() }
                        controlButton("▶") { scene?.moveRight() }
                    }
                    .padding(.bottom, 28)
                }
            }

            // 开始界面。
            if gameState.phase == .ready {
                startOverlay
            }

            // 结束界面。
            if gameState.phase == .gameOver {
                gameOverOverlay
            }
        }
        // 方向键：在 iPad / Mac 上接键盘时也能玩。
        .onKeyPress(.leftArrow) {
            scene?.moveLeft()
            return .handled
        }
        .onKeyPress(.rightArrow) {
            scene?.moveRight()
            return .handled
        }
        .onKeyPress(.upArrow) {
            scene?.jump()
            return .handled
        }
        .onKeyPress(.downArrow) {
            scene?.slide()
            return .handled
        }
        .onAppear {
            setupSceneIfNeeded()
        }
    }

    // MARK: - 界面组件

    private var startOverlay: some View {
        VStack(spacing: 16) {
            Text("🐍 贪吃蛇跑酷")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(.white)
            Text("蛇自动向前跑，躲开障碍，吃苹果变长！")
                .font(.headline)
                .foregroundStyle(.white.opacity(0.9))
                .multilineTextAlignment(.center)
            VStack(alignment: .leading, spacing: 6) {
                Text("👈 👉 滑动或方向键：换道")
                Text("☝️ 上滑：跳过低障碍（橙色）")
                Text("👇 下滑：滑过高障碍（紫色）")
                Text("🧱 红色整格障碍：只能换道躲开")
                Text("🍎 吃苹果：+10 分，蛇变长，速度变快")
            }
            .font(.subheadline)
            .foregroundStyle(.white.opacity(0.85))
            .padding()
            .background(.black.opacity(0.35))
            .cornerRadius(12)

            Button("开始游戏") {
                startGame()
            }
            .font(.title3.bold())
            .padding(.horizontal, 32)
            .padding(.vertical, 14)
            .background(.green)
            .foregroundStyle(.white)
            .cornerRadius(30)

            if gameState.bestScore > 0 {
                Text("最高分：\(gameState.bestScore)")
                    .foregroundStyle(.white.opacity(0.8))
            }
        }
        .padding(24)
        .background(.black.opacity(0.45))
        .cornerRadius(20)
        .padding()
    }

    private var gameOverOverlay: some View {
        VStack(spacing: 14) {
            Text("游戏结束")
                .font(.system(size: 32, weight: .bold))
                .foregroundStyle(.white)
            Text("得分：\(gameState.score)")
                .font(.title2.bold())
                .foregroundStyle(.white)
            Text("最高分：\(gameState.bestScore)")
                .foregroundStyle(.white.opacity(0.85))
            Button("再来一局") {
                startGame()
            }
            .font(.title3.bold())
            .padding(.horizontal, 32)
            .padding(.vertical, 14)
            .background(.green)
            .foregroundStyle(.white)
            .cornerRadius(30)
            Button("回到开始界面") {
                scene?.stopGame()
                gameState.backToReady()
            }
            .foregroundStyle(.white.opacity(0.85))
        }
        .padding(28)
        .background(.black.opacity(0.55))
        .cornerRadius(20)
        .padding()
    }

    private func controlButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(title, action: action)
            .font(.title3.bold())
            .frame(width: 64, height: 56)
            .background(.white.opacity(0.22))
            .foregroundStyle(.white)
            .cornerRadius(14)
    }

    // MARK: - 逻辑

    private func setupSceneIfNeeded() {
        guard scene == nil else { return }
        let newScene = GameScene(size: CGSize(width: 390, height: 844))
        newScene.scaleMode = .resizeFill
        // 场景把分数变化和游戏结束回传给 SwiftUI。
        newScene.onScoreChanged = { newScore in
            gameState.score = newScore
        }
        newScene.onGameOver = { finalScore in
            gameState.endGame(finalScore: finalScore)
        }
        scene = newScene
    }

    private func startGame() {
        gameState.startGame()
        scene?.startGame()
    }

    /// 根据滑动方向决定操作。
    private func handleSwipe(_ translation: CGSize) {
        guard gameState.phase == .playing else { return }
        if abs(translation.width) > abs(translation.height) {
            // 横向滑动：换道。
            if translation.width < 0 {
                scene?.moveLeft()
            } else {
                scene?.moveRight()
            }
        } else {
            // 纵向滑动：上跳，下滑行。
            if translation.height < 0 {
                scene?.jump()
            } else {
                scene?.slide()
            }
        }
    }
}

#Preview {
    ContentView()
}
