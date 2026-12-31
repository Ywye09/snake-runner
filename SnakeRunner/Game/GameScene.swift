import SpriteKit

/// 障碍物类型：不同的躲法。
enum ObstacleType: String {
    /// 低障碍（石头、矮墙）：跳过去，或换道。
    case low
    /// 高障碍（悬空的牌子、横梁）：滑行穿过去，或换道。
    case high
    /// 整格挡住（箱子堆）：只能换道。
    case block

    /// 障碍物的高度（点）。
    var height: CGFloat {
        switch self {
        case .low: return 34
        case .high: return 30
        case .block: return 64
        }
    }

    /// 障碍物颜色。
    var color: SKColor {
        switch self {
        case .low: return .systemOrange
        case .high: return .systemPurple
        case .block: return .systemRed
        }
    }
}

/// SpriteKit 游戏场景：跑道、蛇、障碍物、食物、碰撞、速度都在这里。
final class GameScene: SKScene {

    // MARK: - 对外接口（给 SwiftUI 调用）

    /// 分数变化时回调，参数是当前分数。
    var onScoreChanged: ((Int) -> Void)?
    /// 游戏结束时回调，参数是最终分数。
    var onGameOver: ((Int) -> Void)?

    // MARK: - 内部状态

    private var snake = Snake()
    private var isPlaying = false
    private var speed: CGFloat = GameConfig.startSpeed
    private var score = 0
    private var distanceScoreAccumulator: TimeInterval = 0
    private var spawnTimer: TimeInterval = 0
    private var lastUpdateTime: TimeInterval = 0
    private var roadDashes: [SKShapeNode] = []

    // MARK: - 跑道位置

    /// 三条跑道的横坐标。
    func laneX(_ lane: Int) -> CGFloat {
        let width = size.width
        let positions: [CGFloat] = [width * 0.22, width * 0.5, width * 0.78]
        return positions[max(0, min(GameConfig.laneCount - 1, lane))]
    }

    // MARK: - 场景搭建

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.07, green: 0.16, blue: 0.10, alpha: 1)
        setupRoad()
        setupSnake()
    }

    /// 画跑道：深色路面 + 两条虚线分隔线。
    private func setupRoad() {
        let roadWidth = size.width * 0.72
        let road = SKShapeNode(rectOf: CGSize(width: roadWidth, height: size.height))
        road.fillColor = SKColor(red: 0.13, green: 0.13, blue: 0.15, alpha: 1)
        road.strokeColor = .clear
        road.position = CGPoint(x: size.width / 2, y: size.height / 2)
        road.zPosition = 0
        addChild(road)

        // 两条跑道分隔虚线，移动时会有“向前跑”的感觉。
        for dividerX in [size.width * 0.36, size.width * 0.64] {
            for i in 0..<8 {
                let dash = SKShapeNode(rectOf: CGSize(width: 4, height: 28))
                dash.fillColor = .white.withAlphaComponent(0.5)
                dash.strokeColor = .clear
                dash.position = CGPoint(x: dividerX, y: CGFloat(i) * 110 + 40)
                dash.zPosition = 1
                addChild(dash)
                roadDashes.append(dash)
            }
        }
    }

    private func setupSnake() {
        snake.node.position = CGPoint(x: laneX(1), y: GameConfig.snakeBaseY)
        snake.node.zPosition = 10
        addChild(snake.node)
    }

    // MARK: - 开始 / 结束

    /// 开始一局新游戏：清空场上东西，重置蛇、分数、速度。
    func startGame() {
        // 清掉旧的障碍物和食物。
        for child in children where child.name == "obstacle" || child.name == "food" {
            child.removeFromParent()
        }
        snake.reset { [weak self] lane in self?.laneX(lane) ?? 0 }
        score = 0
        speed = GameConfig.startSpeed
        spawnTimer = 0.5
        distanceScoreAccumulator = 0
        isPlaying = true
        onScoreChanged?(score)
    }

    /// 停止游戏（回到开始界面时调用）。
    func stopGame() {
        isPlaying = false
    }

    private func gameOver() {
        guard isPlaying else { return }
        isPlaying = false
        // 蛇撞上时闪一下红，提示撞到了。
        let flash = SKAction.sequence([
            SKAction.colorize(with: .red, colorBlendFactor: 0.7, duration: 0.1),
            SKAction.colorize(withColorBlendFactor: 0, duration: 0.2),
        ])
        snake.node.run(flash)
        onGameOver?(score)
    }

    // MARK: - 玩家操作（SwiftUI 的手势 / 按钮 / 方向键调用这些方法）

    func moveLeft() { guard isPlaying else { return }; snake.moveLane(direction: -1, laneX: laneX) }
    func moveRight() { guard isPlaying else { return }; snake.moveLane(direction: 1, laneX: laneX) }
    func jump() { guard isPlaying else { return }; snake.jump() }
    func slide() { guard isPlaying else { return }; snake.slide() }

    // MARK: - 生成障碍物和食物

    private func spawnRow() {
        // 70% 生成障碍物，30% 生成食物。
        if Int.random(in: 0..<10) < 7 {
            spawnObstacle()
            // 偶尔在另一条跑道再放一个障碍物，但一定留一条跑道是空的。
            if Bool.random() {
                spawnObstacle(excludingLane: nil, allowDouble: true)
            }
        } else {
            spawnFood()
        }
    }

    private func spawnObstacle(excludingLane: Int? = nil, allowDouble: Bool = false) {
        // 随机选一条跑道；如果是第二个障碍物，避免和第一个同道。
        var lane = Int.random(in: 0..<GameConfig.laneCount)
        if let excludingLane, lane == excludingLane {
            lane = (lane + 1) % GameConfig.laneCount
        }
        let type: ObstacleType = [.low, .high, .block].randomElement() ?? .low

        let width: CGFloat = size.width * 0.20
        let obstacle = SKShapeNode(rectOf: CGSize(width: width, height: type.height), cornerRadius: 8)
        obstacle.fillColor = type.color
        obstacle.strokeColor = .white
        obstacle.lineWidth = 2
        obstacle.name = "obstacle"
        obstacle.zPosition = 5
        obstacle.position = CGPoint(x: laneX(lane), y: size.height + 60)
        // 用 userData 记住类型和跑道，碰撞检测时用。
        obstacle.userData = NSMutableDictionary()
        obstacle.userData?["type"] = type.rawValue
        obstacle.userData?["lane"] = lane
        // 高障碍要画在上面一点，视觉上是“悬空”的。
        if type == .high {
            obstacle.position.y += 30
        }
        addChild(obstacle)
    }

    private func spawnFood() {
        let lane = Int.random(in: 0..<GameConfig.laneCount)
        let food = SKLabelNode(text: "🍎")
        food.fontSize = 30
        food.name = "food"
        food.zPosition = 5
        food.position = CGPoint(x: laneX(lane), y: size.height + 60)
        food.userData = NSMutableDictionary()
        food.userData?["lane"] = lane
        addChild(food)
    }

    // MARK: - 主循环

    override func update(_ currentTime: TimeInterval) {
        // 第一帧先记时间，避免 deltaTime 过大。
        if lastUpdateTime == 0 {
            lastUpdateTime = currentTime
            return
        }
        let deltaTime = min(0.05, currentTime - lastUpdateTime)
        lastUpdateTime = currentTime

        // 跑道虚线向下移动，营造向前跑的感觉。
        for dash in roadDashes {
            dash.position.y -= speed * CGFloat(deltaTime)
            if dash.position.y < -40 {
                dash.position.y += 880
            }
        }

        guard isPlaying else { return }

        // 距离分：每跑 1 秒加 GameConfig.distanceScorePerSecond 分。
        distanceScoreAccumulator += deltaTime
        if distanceScoreAccumulator >= 1 {
            distanceScoreAccumulator = 0
            score += GameConfig.distanceScorePerSecond
            onScoreChanged?(score)
        }

        // 生成间隔随速度变快而缩短。
        let interval = max(
            GameConfig.spawnIntervalMin,
            GameConfig.spawnIntervalStart - (speed - GameConfig.startSpeed) / 400
        )
        spawnTimer -= deltaTime
        if spawnTimer <= 0 {
            spawnTimer = interval
            spawnRow()
        }

        // 蛇身体跟随。
        snake.update(deltaTime: deltaTime)

        // 所有障碍物和食物向下移动，移出画面就删掉，顺便做碰撞检测。
        for child in children {
            guard child.name == "obstacle" || child.name == "food" else { continue }
            child.position.y -= speed * CGFloat(deltaTime)
            if child.position.y < -100 {
                child.removeFromParent()
                continue
            }
            checkCollision(with: child)
        }
    }

    // MARK: - 碰撞检测

    private func checkCollision(with node: SKNode) {
        guard isPlaying else { return }
        // 只在蛇附近才检测，避免误判。
        let snakeY = snake.node.position.y
        guard abs(node.position.y - snakeY) < 42 else { return }
        // 跑道不同就没撞上。
        guard abs(node.position.x - snake.node.position.x) < 48 else { return }

        if node.name == "food" {
            node.removeFromParent()
            score += GameConfig.foodScore
            speed = min(GameConfig.maxSpeed, speed + GameConfig.speedUpPerFood)
            snake.grow()
            onScoreChanged?(score)
            // 吃到时蛇头轻轻弹一下，给个反馈。
            snake.node.run(SKAction.sequence([
                SKAction.scale(to: 1.12, duration: 0.08),
                SKAction.scale(to: 1.0, duration: 0.08),
            ]))
            return
        }

        // 障碍物：看类型和当前动作决定能不能躲过去。
        guard let rawType = node.userData?["type"] as? String,
              let type = ObstacleType(rawValue: rawType) else {
            gameOver()
            return
        }
        switch type {
        case .low:
            // 低障碍：跳起来就能越过。
            if snake.isJumping { return }
        case .high:
            // 高障碍：滑行就能穿过去。
            if snake.isSliding { return }
        case .block:
            // 整格挡住：只能换道，跳和滑都没用。
            break
        }
        gameOver()
    }
}
