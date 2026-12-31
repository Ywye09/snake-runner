import Foundation
import CoreGraphics

/// 全局游戏配置：所有可调数值都集中在这里，方便调手感。
enum GameConfig {
    /// 三条跑道（左 / 中 / 右），用 0、1、2 表示。
    static let laneCount = 3

    /// 初始下落速度（点/秒），障碍物和食物从上往下移的速度。
    static let startSpeed: CGFloat = 260
    /// 最高速度（点/秒）。
    static let maxSpeed: CGFloat = 540
    /// 每吃一个食物，速度增加多少。
    static let speedUpPerFood: CGFloat = 12

    /// 生成间隔（秒），随速度变快而缩短。
    static let spawnIntervalStart: TimeInterval = 0.95
    static let spawnIntervalMin: TimeInterval = 0.45

    /// 吃一个食物得多少分。
    static let foodScore = 10
    /// 每向前跑 1 秒得多少分（距离分）。
    static let distanceScorePerSecond = 2

    /// 蛇头在画面中的固定纵坐标（从底部算起）。
    static let snakeBaseY: CGFloat = 200
    /// 蛇身体每节的间距。
    static let segmentSpacing: CGFloat = 22
    /// 蛇初始身体节数（不含蛇头）。
    static let initialBodyCount = 2
    /// 吃一个食物长几节。
    static let growPerFood = 1

    /// 跳跃高度、持续时间。
    static let jumpHeight: CGFloat = 78
    static let jumpDuration: TimeInterval = 0.55
    /// 滑行持续时间。
    static let slideDuration: TimeInterval = 0.8

    /// UserDefaults 里最高分的 Key。
    static let bestScoreKey = "SnakeRunnerBestScore"
}
