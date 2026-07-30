# OmniGame 编码规范

> 本规范是所有代码贡献（包括 AI 生成代码）的**强制性**标准。  
> 版本：v0.1.0 | 日期：2026-07-30

---

## 一、总体原则

1. **可读性优先**：代码首先是写给人看的，其次才是给机器执行的
2. **一致性**：团队/AI 统一遵循同一套规范，不允许"本地风格"
3. **简洁性**：避免过度设计，不写不必要的代码
4. **可测试性**：代码结构应天然支持单元测试，避免全局状态和隐式依赖

---

## 二、Dart / Flutter 规范

### 2.1 代码格式化

```bash
# 统一格式化命令（行宽 120）
dart format --line-length 120 lib/ test/

# 检查格式（CI 使用）
dart format --set-exit-if-changed --line-length 120 lib/ test/
```

**配置文件**（`.vscode/settings.json`）：
```json
{
  "editor.formatOnSave": true,
  "[dart]": {
    "editor.formatOnSave": true,
    "editor.defaultFormatter": "Dart-Code.dart-code"
  },
  "dart.lineLength": 120,
  "dart.enableSdkFormatter": true
}
```

### 2.2 命名规范

| 类型 | 规范 | 示例 |
| :--- | :--- | :--- |
| 类、枚举、类型别名 | `PascalCase` | `GameController`, `CardState` |
| 扩展（Extension）名 | `PascalCase` | `StringExtensions` |
| 函数、方法、变量 | `camelCase` | `calculateScore()`, `currentScore` |
| 常量（`const`） | `camelCase`（Dart 惯例） | `maxCardCount`, `cardFlipDuration` |
| 私有成员 | `_camelCase` | `_currentScore`, `_resetTimer()` |
| 文件名 | `snake_case.dart` | `game_controller.dart` |
| 包/目录名 | `snake_case` | `lib/game/controllers/` |
| 测试文件 | `{被测文件}_test.dart` | `game_controller_test.dart` |

**命名禁忌**：
- 禁止单字母变量名（除循环变量 `i`、`j`、坐标 `x`、`y`）
- 禁止使用缩写（`btn` → `button`，`cfg` → `config`）
- 禁止使用 `data`、`info`、`manager`、`utils` 等无意义名称
- 布尔变量/函数使用 `is/has/can/should` 前缀（`isVisible`, `hasWon`）

### 2.3 类与函数

```dart
// ✅ 正确：类职责单一，构造参数使用命名参数
class GameController {
  const GameController({
    required this.boardSize,
    this.timeLimit = 0,
  });

  final int boardSize;
  final int timeLimit;
}

// ✅ 正确：函数短小，单一职责（不超过 40 行）
bool checkMatch(CardId firstCard, CardId secondCard) {
  return _board.getPattern(firstCard) == _board.getPattern(secondCard);
}

// ❌ 禁止：超长函数（超过 50 行必须重构）
// ❌ 禁止：一个函数做多件事
```

### 2.4 注释规范

```dart
/// 游戏控制器，负责管理游戏状态和规则判断。
///
/// 使用示例：
/// ```dart
/// final controller = GameController(boardSize: 4);
/// controller.start();
/// ```
class GameController {
  /// 检查两张卡片是否匹配。
  ///
  /// 返回 `true` 表示图案相同，[firstCard] 和 [secondCard] 将保持翻开状态。
  bool checkMatch(CardId firstCard, CardId secondCard) { ... }
}
```

**注释规则**：
- 公开 API（`public` 类、方法、属性）必须有 `///` 文档注释
- 私有方法只在逻辑复杂或非直觉时添加注释，说明**为什么**，不解释**做什么**
- 禁止注释掉的代码（直接删除，Git 历史可找回）
- 禁止 `// TODO: 以后处理` 无期限的 TODO（必须创建 Issue 并在注释中引用）

### 2.5 导入顺序

```dart
// 1. dart: 标准库
import 'dart:ffi';
import 'dart:async';

// 2. package: 外部依赖
import 'package:flutter/material.dart';
import 'package:riverpod/riverpod.dart';

// 3. 本项目内部导入（使用 package: 绝对路径）
import 'package:omni_game/game/models/board_model.dart';
import 'package:omni_game/services/game_engine_service.dart';

// 禁止使用相对路径导入本项目内部模块
// ❌ import '../models/board_model.dart';
// ✅ import 'package:omni_game/game/models/board_model.dart';
```

### 2.6 错误处理

```dart
// ✅ 正确：使用 sealed class 表达结果类型
sealed class GameResult<T> {
  const GameResult();
}

final class GameSuccess<T> extends GameResult<T> {
  const GameSuccess(this.value);
  final T value;
}

final class GameFailure<T> extends GameResult<T> {
  const GameFailure(this.message);
  final String message;
}

// ✅ 正确：仅在系统边界（IO、网络、FFI）捕获异常
Future<GameResult<Board>> loadBoard() async {
  try {
    final data = await _storage.read('board');
    return GameSuccess(Board.fromJson(data));
  } on StorageException catch (e) {
    return GameFailure('Failed to load board: ${e.message}');
  }
}

// ❌ 禁止：catch 所有异常，吞掉错误信息
// ❌ 禁止：在业务逻辑中使用 try-catch 控制流
```

### 2.7 异步规范

```dart
// ✅ 正确：使用 async/await，不用 .then() 嵌套
Future<void> startGame() async {
  final board = await _engineService.initializeBoard();
  _state = GameState.running(board);
}

// ❌ 禁止：回调地狱
void startGame() {
  _engineService.initializeBoard().then((board) {
    _storage.save(board).then((_) { ... });
  });
}

// ✅ 正确：Stream 使用 StreamController 管理生命周期
class TimerService {
  final _controller = StreamController<int>.broadcast();
  Stream<int> get ticks => _controller.stream;

  void dispose() => _controller.close(); // 必须在 dispose 中关闭
}
```

---

## 三、C++ 规范

### 3.1 命名规范

| 类型 | 规范 | 示例 |
| :--- | :--- | :--- |
| 类、结构体 | `PascalCase` | `PhysicsEngine`, `CardBoard` |
| 函数、方法 | `snake_case` | `calculate_physics()`, `check_collision()` |
| 变量 | `snake_case` | `current_score`, `card_count` |
| 成员变量 | `snake_case_`（尾部下划线） | `current_score_`, `board_size_` |
| 常量（`constexpr`/`const`） | `kPascalCase` | `kMaxCards`, `kBoardSize` |
| 宏 | `UPPER_SNAKE_CASE`（尽量避免） | `OMNIGAME_VERSION` |
| 头文件 | `snake_case.h` | `physics_engine.h` |
| 实现文件 | `snake_case.cpp` | `physics_engine.cpp` |
| 命名空间 | `snake_case` | `namespace omnigame {}` |

### 3.2 FFI 导出函数规范

```cpp
// ✅ 必须：所有 FFI 导出函数使用完整修饰
extern "C" __attribute__((visibility("default"))) __attribute__((used))
int32_t omnigame_shuffle_board(int32_t board_size, int32_t* out_board) {
    // 函数命名使用 omnigame_ 前缀，防止符号冲突
    if (board_size <= 0 || out_board == nullptr) {
        return -1; // 返回错误码，不使用 C++ 异常
    }
    // ...
    return 0; // 成功返回 0
}
```

**FFI 规范要点**：
- 导出函数使用 `omnigame_` 前缀，防止全局符号冲突
- 使用 C 基础类型（`int32_t`, `float`, `double`），不使用 C++ 标准库类型跨边界
- 错误通过返回码传递，不使用 C++ 异常（Dart FFI 无法捕获 C++ 异常）
- 指针参数必须做 `nullptr` 检查
- 不跨 FFI 边界传递 C++ 对象指针给 Dart（传 handle/id 代替）

### 3.3 内存管理

```cpp
// ✅ 正确：使用 RAII，优先使用智能指针
class GameBoard {
public:
    explicit GameBoard(int size) : cards_(size) {}
    // 无需手写析构函数

private:
    std::vector<int> cards_;  // 自动管理内存
};

// ✅ 正确：FFI 分配的内存提供对应的释放函数
extern "C" __attribute__((visibility("default"))) __attribute__((used))
int32_t* omnigame_create_board(int32_t size) {
    return new int32_t[size]();
}

extern "C" __attribute__((visibility("default"))) __attribute__((used))
void omnigame_free_board(int32_t* board) {
    delete[] board;
}

// ❌ 禁止：裸 new/delete（在非 FFI 边界处）
// ❌ 禁止：C++ 侧持有 Dart 对象引用
```

### 3.4 头文件规范

```cpp
// physics_engine.h
#pragma once  // 使用 #pragma once 替代传统 include guard

#include <cstdint>
#include <vector>

namespace omnigame {

/// 物理引擎，处理游戏中的碰撞检测和物理计算。
class PhysicsEngine {
public:
    explicit PhysicsEngine(float gravity = 9.8f);
    ~PhysicsEngine() = default;

    // 禁止拷贝，允许移动
    PhysicsEngine(const PhysicsEngine&) = delete;
    PhysicsEngine& operator=(const PhysicsEngine&) = delete;
    PhysicsEngine(PhysicsEngine&&) = default;

    float simulate_step(float delta_time);

private:
    float gravity_;
};

} // namespace omnigame
```

---

## 四、Git 工作流规范

### 4.1 分支命名

| 分支类型 | 命名格式 | 示例 |
| :--- | :--- | :--- |
| 主分支 | `main` | `main` |
| 集成分支 | `develop` | `develop` |
| 功能分支 | `feature/<简短描述>` | `feature/card-flip-animation` |
| 修复分支 | `fix/<简短描述>` | `fix/timer-not-stopping` |
| 文档分支 | `docs/<简短描述>` | `docs/update-readme` |
| 版本升级 | `upgrade/<版本号>` | `upgrade/flutter-3.30` |

### 4.2 Conventional Commits 规范

```
<type>(<scope>): <简短描述（动词开头，现在时，首字母小写）>

[可选正文：详细说明 what 和 why，不说 how]

[可选 footer：Breaking changes / Closes #issue]
```

**type 列表**：

| type | 使用场景 |
| :--- | :--- |
| `feat` | 新功能 |
| `fix` | Bug 修复 |
| `docs` | 文档更新 |
| `style` | 代码格式（不影响逻辑，如 dart format） |
| `refactor` | 重构（不加功能，不修 Bug） |
| `test` | 新增或修改测试 |
| `chore` | 构建脚本、工具配置、依赖更新 |
| `perf` | 性能优化 |
| `ci` | CI/CD 配置更改 |

**示例**：
```
feat(game): add card match validation using C++ engine

The matching logic is now delegated to the C++ physics engine
via FFI for consistent behavior across all platforms.

Closes #15
```

```
fix(ffi): prevent null pointer dereference in board initialization

When board_size is 0, the C++ function now returns early with
error code -1 instead of accessing invalid memory.
```

### 4.3 提交前检查（强制）

```bash
# 提交前必须执行的检查顺序
dart format --set-exit-if-changed --line-length 120 lib/ test/
flutter analyze --fatal-infos
flutter test

# 全部通过后才可以提交
git commit -m "feat(game): ..."
```

---

## 五、项目级配置文件规范

### 5.1 `analysis_options.yaml`

```yaml
include: package:flutter_lints/flutter.yaml

analyzer:
  language:
    strict-casts: true
    strict-inference: true
    strict-raw-types: true
  errors:
    missing_return: error
    dead_code: warning

linter:
  rules:
    # 导入
    - always_use_package_imports: true
    - sort_pub_dependencies: true
    # 代码风格
    - prefer_single_quotes: true
    - trailing_commas: true
    - prefer_const_constructors: true
    - prefer_const_declarations: true
    # 质量
    - avoid_print: true
    - use_key_in_widget_constructors: true
    - unnecessary_this: false
```

### 5.2 `pubspec.yaml` 版本约束

```yaml
name: omni_game
description: Cross-platform game framework with Flutter + C++
version: 0.1.0+1  # MAJOR.MINOR.PATCH+BUILD

environment:
  sdk: '>=3.0.0 <4.0.0'
  flutter: '>=3.29.0'

dependencies:
  flutter:
    sdk: flutter
  # 使用 ^ 约束小版本兼容性
  riverpod: ^2.5.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  ffigen: ^12.0.0
```

---

## 六、禁止事项汇总

```
代码质量
  ❌ 提交未格式化的代码
  ❌ 提交存在 flutter analyze 错误的代码
  ❌ 提交含有调试代码（print / debugPrint）的代码
  ❌ 无期限的 TODO 注释（必须绑定 Issue）
  ❌ 注释掉的死代码
  ❌ 超过 50 行的函数（必须拆分）
  ❌ 单个文件超过 300 行（必须拆分）

架构
  ❌ 在 UI 线程执行阻塞操作
  ❌ Flutter 轮询 C++ 状态（必须事件驱动）
  ❌ C++ 侧持有 Dart 对象引用
  ❌ 手工修改 lib/bindings/native_bindings.dart

安全
  ❌ 硬编码密码、Token、API Key
  ❌ FFI 调用无边界检查
  ❌ C++ 无初始化内存访问

提交
  ❌ 一次提交混合多个不相关功能
  ❌ 不遵循 Conventional Commits 格式
  ❌ force push 到 main / develop 分支
```
