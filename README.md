# 🐍 Snake Runner — 贪吃蛇跑酷（iOS 原型）

一款苹果小游戏原型：**贪吃蛇 + 地铁跑酷**。

蛇自动向前跑，玩家在三条跑道之间换道，跳过低障碍、滑过高障碍，吃苹果得分、变长、越来越快。撞上障碍就游戏结束，可以马上再来一局。

仓库：https://github.com/Ywye09/snake-runner

## 现在的版本：iOS 16.2

- 最低支持 **iOS 16.2**，Xcode 14.2 或更高版本就能打开（推荐 Xcode 14.3 / 15）。
- 之前用的 iOS 17 方向键 API 已经去掉，iOS 16.2 上用滑动和屏幕按钮玩，触屏操作不受影响。
- Bundle ID 默认是 `com.ywye09.snakerunner`，如提示已被占用，改成你自己的即可。

## 玩法

| 操作 | 怎么做 | 用来躲什么 |
|---|---|---|
| 换道 | 左右滑动，或屏幕底部 ◀ ▶ 按钮 | 任何障碍 |
| 跳 | 上滑，或屏幕底部「跳」按钮 | 🟧 低障碍（石头、矮墙） |
| 滑行 | 下滑，或屏幕底部「滑」按钮 | 🟪 高障碍（悬空的牌子、横梁） |
| — | — | 🟥 红色整格障碍只能换道，跳和滑都没用 |

- 🍎 吃苹果：**+10 分**，蛇长一节，速度变快。
- 跑得越远也有距离分，每跑 1 秒 +2 分。
- 速度从 260 点/秒开始，每吃一个苹果 +12，上限 540 点/秒；生成间隔也会随速度缩短。
- 分数、最高分显示在屏幕顶部。最高分存在 `UserDefaults` 里，关掉 App 也不会丢。
- 开始界面点「开始游戏」，撞上后点「再来一局」即可重新开始。

## 在你的 iPhone（iOS 16.2）上签名就能玩

**需要一台 Mac + Xcode，手机本身装不了 Xcode。**

1. 在 Mac 上把仓库 clone 下来，或下载 ZIP 解压，双击打开 `SnakeRunner.xcodeproj`。
2. 用数据线把 iPhone 连上 Mac，手机上点「信任此电脑」，解锁手机。
3. Xcode 顶部先选你的 iPhone 作为运行目标，不要选模拟器。
4. 在 Xcode 里登录 Apple ID：Xcode > Settings > Accounts，点 + 加你的 Apple ID，免费的个人账号就可以。
5. 点左侧 `SnakeRunner` target > **Signing & Capabilities**，勾上 **Automatically manage signing**，Team 选你自己的 Apple ID。
   - Bundle ID 默认是 `com.ywye09.snakerunner`，如果提示已被占用，改成你自己的，例如 `com.你的名字.snakerunner`。
6. 按 **⌘R** 运行，Xcode 会把 App 签名装到你手机上。
7. 第一次打开时手机会提示开发者不受信任：去 iPhone 的 **设置 > 通用 > VPN 与设备管理 > 开发者 App**，点你的 Apple ID，点「信任」，再回到桌面打开 Snake Runner 就能玩了。

免费个人账号的说明：
- 不用花钱，不用加入 Apple Developer Program（99 美元/年）就能装到自己手机上玩。
- 免费签名有效期是 7 天，到期后在 Xcode 里再按一次 ⌘R 重新签名安装就行。
- 同一时间最多装 3 个自己签名的 App。

## 在模拟器里玩

1. 把整个 `snake-runner` 文件夹拷到 Mac 上。
2. 双击打开 `SnakeRunner.xcodeproj`。
3. 顶部设备栏选一台 iPhone 模拟器，例如 iPhone 14，iOS 16.2+。
4. 按 **⌘R** 运行，开始界面点「开始游戏」就能玩，模拟器里用鼠标拖动来滑动，也可以点底部 ◀ 跳 / 滑 / ▶ 按钮。

> 注意：本项目是在 Linux 环境下手写的，没有经过 Xcode 实际编译。如果打开后报某个小错（例如某个 API 在你那台 Xcode 版本里名字略有不同），按 Xcode 的 Fix-it 提示修一下即可，游戏逻辑本身不需要改。

## 不需要联网 / 不需要第三方库

- 只用系统自带的 **SwiftUI + SpriteKit**，没有 CocoaPods、没有 Swift Package 依赖，打开就能跑。
- 没有联网、没有账号、没有广告。

## 文件结构

```
snake-runner/
├── README.md                          # 本文件
├── SnakeRunner.xcodeproj/
│   └── project.pbxproj                # Xcode 工程文件（iOS 16.2，Swift 5）
└── SnakeRunner/                       # App Target
    ├── SnakeRunnerApp.swift           # App 入口（@main）
    ├── ContentView.swift              # SwiftUI 界面：游戏画面 + 分数 + 开始/结束界面 + 手势/按钮
    ├── Game/
    │   ├── GameScene.swift            # SpriteKit 场景：跑道、生成、移动、碰撞、速度、分数
    │   └── Snake.swift                # 蛇：蛇头 + 身体节、换道、跳、滑行、变长
    ├── Models/
    │   ├── GameConfig.swift           # 所有可调数值：速度、生成间隔、跳多高、滑多久……
    │   └── GameState.swift            # 分数 / 最高分 / 游戏阶段（ObservableObject）
    └── Assets.xcassets/               # App 图标占位 + AccentColor
        ├── Contents.json
        ├── AppIcon.appiconset/
        └── AccentColor.colorset/
```

## 怎么调手感

想改难度、速度、手感，只改 `SnakeRunner/Models/GameConfig.swift` 里的数字，不用动游戏逻辑，例如：

- `startSpeed`：初始速度
- `maxSpeed` / `speedUpPerFood`：速度上限 / 每吃一个苹果加速多少
- `spawnIntervalStart` / `spawnIntervalMin`：障碍物生成间隔
- `jumpHeight` / `jumpDuration` / `slideDuration`：跳多高、跳多久、滑多久
- `foodScore`：吃一个苹果多少分

## 下一步可以做的事（建议顺序）

1. 先在真机或模拟器里跑通，确认换道、跳、滑、吃、撞、重开都没问题。
2. 把占位 App 图标换成真正的图标（Assets.xcassets → AppIcon）。
3. 加音效和震动：吃到苹果「叮」一声，撞上时震一下。
4. 加道具：磁铁（自动吸苹果）、护盾（撞一次不死）、双倍分。
5. 把跑道做成真正的 3D 纵深（目前是俯视 2D 跑道，障碍物从上往下移），或换成 SpriteKit 的横版卷轴。
6. 再考虑上架 App Store：加隐私政策、适配 iPad、做 TestFlight 内测。
