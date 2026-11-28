# OmniGame 架构设计文档

> 版本：v1.0 | 日期：2026-11-28 | 状态：正式
> 覆盖代码版本：v1.3.0+13（commit `8d96f99`）

---

## 一、概述

**OmniGame** 是 Flutter(Dart) + C++17 混合架构的跨平台游戏框架（"One Code, Everywhere"），当前包含两款游戏：

| 游戏 | 模式标识 | 逻辑位置 | 说明 |
| :--- | :--- | :--- | :--- |
| 记忆翻牌 | `memory` | `lib/game/`（引擎可下沉 C++） | 4×4 棋盘、8 对卡片、计分与计时 |
| 贪吃蛇 | `snake` | `lib/game/snake/`（纯 Dart） | 12×20 网格、180ms 步进循环 |

### 1.1 核心架构决策

| 决策 | 选择 | 理由 |
| :--- | :--- | :--- |
| 状态管理 | 手写 `ChangeNotifier`（无 Riverpod/Provider） | 零依赖、可测性好；Riverpod 已在 pubspec 预留，为后续迁移方向 |
| 模型设计 | 不可变值对象，变更返回新实例 | 快照可比对，天然支持测试与重放 |
| 平台分叉 | 单点条件导出（`if (dart.library.ffi)`） | 全项目只有一个平台分叉文件，其余代码平台无关 |
| C++ 依赖方式 | 引擎持有 `GameEngineService?` 可空引用，null 时回退纯 Dart | C++ 是可选加速器而非硬依赖，Web/测试无需原生库 |
| 环境一致性 | Docker（dev + prod），缓存全落宿主机 | 无需本地安装 Flutter，UID/GID 与本地用户对齐 |

---

## 二、静态分层/模块结构

### 2.1 分层总览

```mermaid
graph TD
    subgraph ENTRY["入口层"]
        MAIN["main.dart<br/>runApp"]
        APP["app.dart · OmniGameApp<br/>装配 ThemeController"]
    end

    subgraph CORE["公共层 lib/core"]
        THEME["ThemeController + ThemeScope<br/>三套主题 · InheritedNotifier 注入"]
        CONST["app_constants.dart<br/>全局常量"]
    end

    subgraph UI["UI 层 lib/ui"]
        MENU["MenuScreen 主菜单<br/>导航 + 主题选择器"]
        GAMESCR["GameScreen 翻牌页<br/>计分栏/棋盘网格/胜利弹窗"]
        SNAKESC["SnakeScreen 贪吃蛇页<br/>GridView 渲染 + 方向键盘"]
        CARDW["GameCardWidget<br/>AnimatedSwitcher 翻转动画"]
    end

    subgraph CTRL["控制器层（状态管理）"]
        GC["GameController · ChangeNotifier<br/>回合状态机/计分规则"]
        SC["SnakeController · ChangeNotifier<br/>180ms 步进循环/碰撞检测"]
        GSTATE["game_state.dart<br/>GameState/GamePhase（遗留未使用）"]
    end

    subgraph ENGINE["引擎层 lib/game/engine"]
        SHUF["ShuffleEngine<br/>初始棋盘洗牌"]
        MATCH["MatchEngine<br/>配对判断"]
    end

    subgraph MODEL["模型层 lib/game/models（不可变值对象）"]
        BM["BoardModel 棋盘<br/>16 卡 · matchedPairs · isComplete"]
        CM["CardModel 卡片<br/>id/pattern/CardState · flip/mark 拷贝方法"]
    end

    subgraph SVC["服务层 lib/services（平台抽象）"]
        GES["GameEngineService<br/>条件导出统一入口"]
        GESD["game_engine_service_dart.dart<br/>纯 Dart 实现（Web/测试）"]
        GESF["game_engine_service_ffi.dart<br/>dart:ffi 实现（原生平台）"]
        SAVE["SaveService<br/>按模式保存最佳分数"]
        TIMER["TimerService<br/>秒级 tick 广播流"]
    end

    subgraph NATIVE["核心层 native（C++17）"]
        H["include/omnigame/game_engine.h<br/>extern C API 契约"]
        CPP["src/game_engine.cpp<br/>mt19937_64 Fisher-Yates + 比较"]
        CMAKE["CMakeLists.txt<br/>→ omni_game_native.so/.dll（隐藏符号）"]
    end

    MAIN --> APP
    APP --> THEME
    APP --> MENU
    MENU --> GAMESCR
    MENU --> SNAKESC
    MENU --> THEME
    GAMESCR --> GC
    GAMESCR --> CARDW
    GAMESCR --> SAVE
    SNAKESC --> SC
    SNAKESC --> SAVE
    GC --> SHUF
    GC --> MATCH
    GC --> TIMER
    GC --> BM
    SHUF --> BM
    SHUF --> CM
    MATCH --> BM
    MATCH --> CM
    SHUF -.->|"可选注入"| GES
    MATCH -.->|"可选注入"| GES
    GES --> GESD
    GES --> GESF
    GESF -.->|"dart:ffi 符号绑定"| CPP
    CPP --> H
    CMAKE -.- CPP
```

**依赖方向**：`入口 → UI → 控制器 → 引擎/服务 → 模型`，严格单向；C++ 层只被 FFI 服务单向调用，不知道 Dart 的存在。引擎层依赖 `GameEngineService` 抽象而非具体实现（依赖倒置），Dart/FFI 两实现经条件导出互斥编译。

### 2.2 模块职责表

| 模块 | 位置 | 职责 | 关键点 |
| :--- | :--- | :--- | :--- |
| 入口/装配 | `lib/main.dart`、`lib/app.dart` | 启动应用、创建并加载 `ThemeController`、`AnimatedBuilder` 响应主题、`ThemeScope` 向下注入 | 全局唯一的组合根（组合根现状见 §六.1） |
| 主题公共层 | `lib/core/theme/theme_controller.dart` | light/dark/ocean 三套 Material3 主题、持久化（shared_preferences）、`ThemeScope.of(context)` 获取 | InheritedNotifier 模式 |
| UI 层 | `lib/ui/screens/`、`lib/ui/widgets/` | 页面导航、渲染、手势；不写游戏规则 | Screen 持有 Controller 并监听；`GameCardWidget` 翻转动画，emoji 映射 8 种 pattern |
| GameController | `lib/game/controllers/game_controller.dart` | 翻牌状态机（firstFlipped / evaluating / won）、计分（+10/对，错 5 次后 -2/次）、800ms 评估延迟、订阅计时流 | 规则参数全部具名常量（`kMatchScore` 等），可直接单测 |
| SnakeController | `lib/game/snake/snake_controller.dart` | 12×20 网格、180ms 步进、反向保护（`_queuedDirection`）、食物生成、碰撞终结 | `step()` 与计时器解耦便于测试 |
| 引擎层 | `lib/game/engine/` | `ShuffleEngine`（洗牌）、`MatchEngine`（配对），返回 `(MatchResult, BoardModel)` | 持有 `GameEngineService?`，null 时回退纯 Dart |
| 模型层 | `lib/game/models/` | 不可变值对象 `CardModel` / `BoardModel` | 16 卡 = 4×4，8 对；`BoardModel.isComplete` 即胜利条件 |
| 服务层 | `lib/services/` | `GameEngineService` 条件导出（唯一平台分叉点）、`SaveService` 最佳分数、`TimerService` 计时流 | FFI 库查找三级回退；存档键前缀 `omnigame.save.<mode>.*` |
| C++ 核心 | `native/` | extern C 三函数 API：`omnigame_shuffle` / `omnigame_check_match` / `omnigame_version` | CMake 产出无 `lib` 前缀共享库，符号默认隐藏，`/W4 /WX` 严格告警 |
| DevOps | `docker/`、`.github/workflows/`、`scripts/`、`test/` | 开发容器、生产多阶段镜像、CI 四阶段、CD 发布 | 71 测试用例；`integration_test/` 仅有 `.gitkeep` |

---

## 三、运行时核心链路

### 3.1 记忆翻牌主链路（时序）

```mermaid
sequenceDiagram
    participant U as 玩家
    participant GS as GameScreen (UI)
    participant GC as GameController
    participant SE as ShuffleEngine
    participant ME as MatchEngine
    participant TS as TimerService
    participant SV as SaveService

    GS->>GC: new GameController() + addListener
    GC->>SE: createShuffledBoard()
    SE-->>GC: BoardModel(16 卡随机)
    GC->>TS: start() (Timer.periodic 1s)
    TS-->>GC: ticks 流 → notifyListeners()
    GC-->>GS: setState → 渲染 4×4 棋盘

    loop 每回合（800ms 评估延迟锁输入）
        U->>GS: 点击卡片 id
        GS->>GC: flipCard(id)
        GC->>GC: 第一张 → flipUp + notify
        U->>GS: 点击第二张
        GS->>GC: flipCard(id2) → isEvaluating=true
        GC->>ME: 延迟 800ms 后 evaluate(board, c1, c2)
        ME-->>GC: (MatchResult, 新 BoardModel)
        alt 配对成功
            GC->>GC: score +10 → 8 对全中则 isWon=true, TS.stop()
        else 配对失败
            GC->>GC: 翻回背面, mismatch>5 后每次 -2
        end
        GC-->>GS: notifyListeners → setState
    end

    GC-->>GS: isWon=true
    GS->>SV: saveBest(GameSave{mode:'memory'})
    GS->>GS: VictoryDialog → 再来一局 startNewGame()
```

### 3.2 贪吃蛇运行时循环

```mermaid
flowchart LR
    A["Timer.periodic<br/>每 180ms"] --> B["SnakeController.step()"]
    B --> C{"撞墙 或<br/>撞到自己?"}
    C -->|"是"| D["isGameOver = true<br/>取消计时器"]
    C -->|"否"| E["蛇头前进<br/>吃到食物: +10 分并重新刷食物<br/>否则去尾"]
    D --> F["notifyListeners()"]
    E --> F
    F --> G["SnakeScreen setState<br/>GridView 整格重绘"]
    H["玩家按键 turn()"] -.->|"禁止 180° 掉头<br/>写入 queuedDirection"| B
    I["Game Over"] --> J["SaveService.saveBest<br/>mode:'snake'"]
```

### 3.3 平台桥接链路（条件编译 + FFI）

```mermaid
flowchart TB
    IMP["引擎层 import<br/>'services/game_engine_service.dart'"] --> CE{"条件导出<br/>if (dart.library.ffi)"}
    CE -->|"Web / 无 ffi 环境"| DART["game_engine_service_dart.dart<br/>纯 Dart Fisher-Yates + =="]
    CE -->|"Linux / Android / 桌面"| FFI["game_engine_service_ffi.dart<br/>DynamicLibrary.open"]
    FFI --> LOOK["库查找顺序：<br/>① 环境变量 OMNIGAME_NATIVE_LIB<br/>② 可执行文件同级目录（打包产物）<br/>③ native/build/（开发环境）"]
    LOOK --> LIB["omni_game_native.so / .dll"]
    LIB --> BIND["FFI 绑定三函数：<br/>omnigame_shuffle(boardSize, out*, seed)<br/>omnigame_check_match(a, b)<br/>omnigame_version()"]
    BIND --> CPP["game_engine.cpp<br/>C++17 · 符号默认隐藏<br/>-Wall -Wextra -Werror"]
    LINUX["linux/CMakeLists.txt:108-109<br/>add_subdirectory(native)<br/>install → bundle/lib"] -.- LIB
```

### 3.4 数据与状态管理

- **UI 状态**：两个 `ChangeNotifier`（`GameController`、`SnakeController`）+ `setState`；主题经 `InheritedNotifier`（`ThemeScope`）下发。
- **领域状态**：不可变值对象（`CardModel` / `BoardModel`），控制器内持有当前快照，变更产生新实例后 `notifyListeners()`。
- **持久化**：统一走 `shared_preferences`（Web → localStorage；原生 → 本地偏好存储），两类数据：
  - 最佳分数：`omnigame.save.<mode>.{mode,score,elapsed}`（`SaveService`，只存最佳）
  - 主题预设：`omnigame.theme.preset`（`ThemeController`，存枚举 index）
- **无远程服务**：不依赖网络，一切数据本地化。

---

## 四、构建与 CI/CD 视角

```mermaid
flowchart LR
    subgraph LOCAL["开发闭环（Docker 全本地化）"]
        DEV["docker compose up dev<br/>ghcr.io/cirruslabs/flutter:3.29.0<br/>代码/缓存全挂载宿主机 .docker/"]
        LOOP["改一段 → format(120列) → analyze<br/>→ 单测 → 烟测"]
        SCRIPTS["scripts/<br/>pre-commit / format / analyze / test<br/>/ build_native / build_all"]
    end
    subgraph CI["ci.yml · push/PR 触发"]
        V["① Format & Analyze"]
        T["② flutter test --coverage → Codecov"]
        BMX["③ 构建矩阵 web / apk / linux"]
        DVER["④ Docker 镜像构建验证（不推送）"]
    end
    subgraph REL["cd.yml · tag v* 触发"]
        PUSHIMG["多阶段构建 → 推送<br/>ghcr.io/&lt;owner&gt;/omnigame:版本+latest"]
        GHREL["创建 GitHub Release"]
        PROD["prod 服务: nginx:alpine<br/>:3005 + 健康检查"]
    end
    LOCAL --> CI --> REL --> PROD
```

- **原生库集成**：Linux 构建由 `linux/CMakeLists.txt` `add_subdirectory(native)` 并 `install(TARGETS omni_game_native ...)` 到 `bundle/lib`；APK 构建走 Gradle。
- **生产镜像**：`docker/Dockerfile` 多阶段（flutter build web → nginx:alpine），SPA 路由由 `docker/nginx.conf` 支持。

---

## 五、目录结构速览

```
omni_game/
├── .github/workflows/        # ci.yml（质量/测试/构建矩阵/Docker 验证）+ cd.yml（tag 发布）
├── .vscode/ .fvm/            # 编辑器与 Flutter 版本锁定（提交入库，保证一致性）
├── android/ linux/ web/      # 平台壳（Android namespace: com.example.omni_game）
├── assets/                   # images/ audio/
├── docker/                   # Dockerfile（生产多阶段）/ Dockerfile.dev / compose / nginx.conf
├── docs/                     # 全套工程文档（本文件为架构总纲）
├── integration_test/         # 仅 .gitkeep（E2E 待落地）
├── lib/
│   ├── main.dart / app.dart  # 入口与装配
│   ├── core/                 # constants / theme
│   ├── game/
│   │   ├── models/           # CardModel / BoardModel（不可变）
│   │   ├── engine/           # ShuffleEngine / MatchEngine
│   │   ├── controllers/      # GameController（game_state.dart 遗留未使用）
│   │   └── snake/            # SnakeController
│   ├── services/             # GameEngineService（条件导出）/ SaveService / TimerService
│   └── ui/                   # screens/ widgets/ adapters/
├── native/                   # C++17：include / src / CMakeLists.txt
├── scripts/                  # format / analyze / test / pre-commit / build_native / build_all
└── test/                     # 11 个测试文件，71 用例
```

---

## 六、架构现状与技术债（2026-11-28 基线）

以下为通读全部源码后确认的事实，作为后续迭代的基线记录：

1. **FFI 链路已建成但未接线**：`GameScreen` 以无参构造 `GameController()`（`lib/ui/screens/game_screen.dart:23`），`engineService=null` → 引擎在所有平台都走纯 Dart 回退。C++ 引擎仅被测试经 `OMNIGAME_NATIVE_LIB` 环境变量验证过，生产路径未实际调用。**改进方向**：组合根按平台注入 `GameEngineService`（Web 用 Dart 实现，原生用 FFI 实现）。
2. **遗留未使用文件**：`lib/game/controllers/game_state.dart`（GameState/GamePhase）无任何引用，且以 `dynamic` 规避循环导入，属早期设计残留，可删除或重写为类型安全快照。
3. **版本号失同步**：`lib/core/constants/app_constants.dart:8` 的 `appVersion='0.1.0'` 落后于 pubspec `1.3.0+13`；C++ `kVersion`（game_engine.cpp:8）为 `0.3.0`。建议统一为单一来源（pubspec）。
4. **预留未启用依赖**：pubspec 声明 `flutter_riverpod`、`go_router` 但代码未使用（导航用 `Navigator.push`）。为 docs/version-iteration-plan.md 规划的迁移方向，启用前二者属冗余依赖。
5. **E2E 空缺**：`integration_test/` 仅 `.gitkeep`，docs/e2e-test-checklist.md 的 24 个用例尚未代码化。
6. **架构亮点**（保持项）：条件导出把平台分叉收敛到单一文件；不可变模型使状态可快照、可回放；Docker 缓存与 UID/GID 全本地化，避免跨环境权限问题；C++ 侧严格编译告警 + 符号隐藏，ABI 面最小。

---

## 七、维护约定

- 本文档为架构总纲：**结构性变更**（新增层、变更依赖方向、更换状态管理方案、修改 FFI 契约）必须同步更新本文档。
- 文中图表使用 Mermaid，随文档版本演进；行号引用以提交时基线为准，漂移后请顺手更新。
- 迭代过程记录见 [docs/ai-progress-log.md](ai-progress-log.md)；需求背景见 [docs/project-overview.md](project-overview.md)。
