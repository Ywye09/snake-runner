import SpriteKit

/// 蛇：由蛇头 + 若干身体节组成。
/// 蛇在画面里纵向位置基本固定（在底部附近），
/// 横向在三条跑道之间移动；跳跃和滑行是对整个蛇的整体动作。
final class Snake {
    /// 蛇整体的容器节点，跳跃 / 滑行时移动或缩放这个节点。
    let node = SKNode()

    /// 当前所在跑道：0 = 左，1 = 中，2 = 右。
    private(set) var lane = 1

    /// 身体节点：第一个是蛇头，后面是身体节。
    private var segments: [SKShapeNode] = []

    /// 是否正在跳跃 / 滑行。
    private(set) var isJumping = false
    private(set) var isSliding = false

    private var jumpWorkItem: DispatchWorkItem?
    private var slideWorkItem: DispatchWorkItem?

    /// 蛇头的基准纵坐标（在容器里的相对位置为 0，容器放在 GameConfig.snakeBaseY）。
    private let headRadius: CGFloat = 17
    private let bodyRadius: CGFloat = 14

    init() {
        buildInitialBody()
    }

    /// 初始身体：1 个蛇头 + GameConfig.initialBodyCount 节身体。
    private func buildInitialBody() {
        // 蛇头：绿色圆 + 两只眼睛。
        let head = SKShapeNode(circleOfRadius: headRadius)
        head.fillColor = .systemGreen
        head.strokeColor = .white
        head.lineWidth = 2
        head.zPosition = 10
        node.addChild(head)
        segments.append(head)

        // 眼睛。
        for dx in [-6.0, 6.0] {
            let eye = SKShapeNode(circleOfRadius: 3.5)
            eye.fillColor = .white
            eye.strokeColor = .clear
            eye.position = CGPoint(x: dx, y: 7)
            eye.zPosition = 11
            head.addChild(eye)
            let pupil = SKShapeNode(circleOfRadius: 1.8)
            pupil.fillColor = .black
            pupil.strokeColor = .clear
            pupil.position = CGPoint(x: dx, y: 8)
            pupil.zPosition = 12
            head.addChild(pupil)
        }

        for _ in 0..<GameConfig.initialBodyCount {
            addSegment()
        }
    }

    /// 在蛇尾加一节身体。
    func addSegment() {
        let segment = SKShapeNode(circleOfRadius: bodyRadius)
        // 身体颜色由浅绿渐变，越靠后越暗一点。
        let shade = CGFloat(segments.count) * 0.06
        segment.fillColor = SKColor(red: 0.2 + shade * 0.2, green: 0.75 - shade * 0.15, blue: 0.3, alpha: 1)
        segment.strokeColor = .white
        segment.lineWidth = 1
        segment.zPosition = 9
        // 新的一节先放在蛇尾后面，下一帧 update 会把它排好。
        segment.position = CGPoint(x: 0, y: -CGFloat(segments.count) * GameConfig.segmentSpacing)
        node.addChild(segment)
        segments.append(segment)
    }

    /// 吃到食物：变长一节。
    func grow() {
        for _ in 0..<GameConfig.growPerFood {
            addSegment()
        }
    }

    /// 每一帧调用：让身体节依次跟在蛇头后面，形成拖尾。
    /// 这里用简单的“每节向上一节的位置靠拢”，手感够用且不容易穿帮。
    func update(deltaTime: TimeInterval) {
        guard segments.count > 1 else { return }
        // 从尾部往前，每节向它前面那节的位置移动一部分。
        // 系数越大跟得越紧，身体越硬；越小越像“软软的蛇”。
        let followSpeed = min(1, deltaTime * 14)
        for i in stride(from: segments.count - 1, through: 1, by: -1) {
            let target = segments[i - 1].position
            let current = segments[i].position
            segments[i].position = CGPoint(
                x: current.x + (target.x - current.x) * followSpeed,
                y: target.y - GameConfig.segmentSpacing
                    + (current.y - (target.y - GameConfig.segmentSpacing)) * followSpeed
            )
        }
    }

    /// 换道：左 -1，右 +1，超出范围则不动。
    func moveLane(direction: Int, laneX: (Int) -> CGFloat) {
        let newLane = lane + direction
        guard newLane >= 0 && newLane < GameConfig.laneCount else { return }
        lane = newLane
        // 横向平滑移动，0.15 秒到位。
        let move = SKAction.moveTo(x: laneX(lane), y: node.position.y, duration: 0.15)
        move.timingMode = .easeOut
        node.run(move)
    }

    /// 跳跃：整条蛇向上弹起，持续 GameConfig.jumpDuration。
    /// 跳跃期间可以越过“低障碍”（石头、矮墙）。
    func jump() {
        guard !isJumping else { return }
        isJumping = true
        jumpWorkItem?.cancel()

        let up = SKAction.moveBy(x: 0, y: GameConfig.jumpHeight, duration: 0.22)
        up.timingMode = .easeOut
        let down = SKAction.moveBy(x: 0, y: -GameConfig.jumpHeight, duration: 0.33)
        down.timingMode = .easeIn
        node.run(SKAction.sequence([up, down]))

        let workItem = DispatchWorkItem { [weak self] in
            self?.isJumping = false
        }
        jumpWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + GameConfig.jumpDuration, execute: workItem)
    }

    /// 滑行：整条蛇压扁，持续 GameConfig.slideDuration。
    /// 滑行期间可以穿过“高障碍”（悬空的牌子、横梁）。
    func slide() {
        guard !isSliding else { return }
        isSliding = true
        slideWorkItem?.cancel()

        node.run(SKAction.scaleY(to: 0.55, duration: 0.12))
        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.node.run(SKAction.scaleY(to: 1.0, duration: 0.12))
            self.isSliding = false
        }
        slideWorkItem = workItem
        DispatchQueue.main.asyncAfter(deadline: .now() + GameConfig.slideDuration, execute: workItem)
    }

    /// 重置到初始状态（重新开始时调用）。
    func reset(laneX: (Int) -> CGFloat) {
        lane = 1
        isJumping = false
        isSliding = false
        jumpWorkItem?.cancel()
        slideWorkItem?.cancel()
        node.removeAllActions()
        node.setScale(1.0)
        node.position = CGPoint(x: laneX(1), y: GameConfig.snakeBaseY)

        // 只保留初始身体，多的节删掉。
        while segments.count > 1 + GameConfig.initialBodyCount {
            segments.last?.removeFromParent()
            segments.removeLast()
        }
        // 把剩下的节排回直线。
        for (index, segment) in segments.enumerated() {
            segment.position = CGPoint(x: 0, y: -CGFloat(index) * GameConfig.segmentSpacing)
        }
    }
}
