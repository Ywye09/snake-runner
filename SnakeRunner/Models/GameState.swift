import Foundation

/// 游戏状态：开始 / 进行中 / 结束。
enum GamePhase {
    case ready      // 开始界面
    case playing    // 进行中
    case gameOver   // 结束界面
}

/// 连接 SpriteKit 场景和 SwiftUI 界面的状态。
/// 分数变化、最高分、游戏阶段都由这里统一管理，
/// SwiftUI 界面订阅它就能自动刷新。
final class GameState: ObservableObject {
    @Published var score = 0
    @Published var phase: GamePhase = .ready

    /// 最高分，存在 UserDefaults 里，关掉 App 也不会丢。
    @Published var bestScore: Int {
        didSet {
            UserDefaults.standard.set(bestScore, forKey: GameConfig.bestScoreKey)
        }
    }

    init() {
        self.bestScore = UserDefaults.standard.integer(forKey: GameConfig.bestScoreKey)
    }

    /// 开始一局新游戏。
    func startGame() {
        score = 0
        phase = .playing
    }

    /// 游戏结束：结算分数，刷新最高分。
    func endGame(finalScore: Int) {
        score = finalScore
        if finalScore > bestScore {
            bestScore = finalScore
        }
        phase = .gameOver
    }

    /// 回到开始界面。
    func backToReady() {
        score = 0
        phase = .ready
    }
}
