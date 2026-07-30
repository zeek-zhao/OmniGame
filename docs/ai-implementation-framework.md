# OmniGame AI 实现框架

> 本文档定义 AI Coding Agent 在实现 OmniGame 时的**工作流程、决策框架和质量标准**。
> 
> 版本：v0.1.0 | 日期：2026-07-30

---

## 一、AI 实现工作流（标准流程）

每一个功能单元（Feature / Fix / Refactor）必须严格按以下步骤执行：

```
┌─────────────────────────────────────────────────────────────┐
│  Step 1：需求理解                                            │
│  · 阅读 docs/requirements/ 中的相关需求                     │
│  · 确认功能边界，不超出当前迭代范围                          │
│  · 有歧义时主动提问，不假设需求                              │
├─────────────────────────────────────────────────────────────┤
│  Step 2：方案设计                                            │
│  · 确认所在层次（UI层/通信层/C++层）                         │
│  · 评估对现有代码的影响范围                                  │
│  · 在 ai-progress-log.md 中记录设计决策                      │
├─────────────────────────────────────────────────────────────┤
│  Step 3：编码实现                                            │
│  · 遵循 coding-standards.md 中的所有规范                     │
│  · 先写测试（TDD 优先），再写实现                            │
│  · 每个文件改动不超过 300 行                                 │
├─────────────────────────────────────────────────────────────┤
│  Step 4：格式化与验证                                        │
│  · dart format lib/ test/                                    │
│  · flutter analyze --fatal-infos                             │
│  · flutter test（确保现有测试全部通过）                       │
├─────────────────────────────────────────────────────────────┤
│  Step 5：提交代码                                            │
│  · 提交信息遵循 Conventional Commits 规范                    │
│  · 每个提交只做一件事                                        │
│  · 在 ai-progress-log.md 中记录变更摘要                      │
├─────────────────────────────────────────────────────────────┤
│  Step 6：代码审查（自检）                                    │
│  · 检查安全性（OWASP Top 10）                                │
│  · 检查性能热路径                                            │
│  · 检查是否有未处理的边界情况                                │
└─────────────────────────────────────────────────────────────┘
```

---

## 二、决策框架

### 2.1 技术选型决策树

```
需要实现新功能？
    │
    ├─ 涉及 UI / 动画 / 用户交互？
    │       └─ Flutter (Dart) 实现
    │
    ├─ 涉及物理 / AI / 数学密集计算？
    │       └─ C++ 实现 + FFI 暴露接口
    │
    ├─ 涉及系统 API（电池/振动/文件系统）？
    │       └─ Platform Channel + Pigeon
    │
    └─ 纯数据处理（JSON解析/格式转换）？
            ├─ 简单场景：Dart 实现
            └─ 大量数据 / 高频调用：考虑 C++ 实现
```

### 2.2 性能优化决策

- 先测量，后优化。未经 profiling 不做过度优化
- FFI 调用本身很快，瓶颈通常在数据拷贝和 UI 线程阻塞
- 禁止在 Flutter UI 线程（main isolate）中执行阻塞操作
- C++ 侧使用线程池处理重型任务，不阻塞 FFI 调用线程

### 2.3 错误处理原则

```dart
// ✅ 正确：明确错误边界，使用 Result 类型
sealed class GameResult<T> {
  const GameResult();
}
class GameSuccess<T> extends GameResult<T> { final T value; ... }
class GameError<T> extends GameResult<T> { final String message; ... }

// ❌ 错误：吞掉异常，或在 UI 层 catch 所有异常
try { ... } catch (e) { print(e); } // 禁止
```

---

## 三、代码实现规范速查

> 完整规范见 [coding-standards.md](./coding-standards.md)

### 3.1 文件命名

| 类型 | 命名规则 | 示例 |
| :--- | :--- | :--- |
| Dart 文件 | `snake_case.dart` | `physics_service.dart` |
| C++ 头文件 | `snake_case.h` | `physics_engine.h` |
| C++ 实现文件 | `snake_case.cpp` | `physics_engine.cpp` |
| Widget 文件 | `snake_case_widget.dart` | `game_card_widget.dart` |
| 测试文件 | `{被测文件名}_test.dart` | `physics_service_test.dart` |

### 3.2 Dart 类型与命名

```dart
// 类：PascalCase
class PhysicsService {}

// 变量/方法：camelCase
final cardController = CardController();
void calculateScore() {}

// 常量：lowerCamelCase（Dart 风格）
const maxCardCount = 16;
const double cardFlipDuration = 0.3;

// 私有成员：_前缀
int _currentScore = 0;
void _resetTimer() {}
```

### 3.3 C++ 命名

```cpp
// 类：PascalCase
class PhysicsEngine {};

// 函数/方法：snake_case
void calculate_physics();
bool check_collision(float x, float y);

// 常量：kPascalCase
constexpr int kMaxCards = 16;

// 成员变量：snake_case_（尾部下划线）
int current_score_;
```

---

## 四、测试策略

### 4.1 测试覆盖要求

| 层次 | 覆盖率目标 | 测试类型 |
| :--- | :--- | :--- |
| 游戏逻辑（`game/`） | ≥ 80% | 单元测试 |
| FFI 服务（`services/`） | ≥ 70% | 单元 + 集成测试 |
| UI 组件（`ui/`） | ≥ 60% | Widget 测试 |
| C++ 核心（`native/`） | ≥ 70% | GTest 单元测试 |

### 4.2 测试命名规范

```dart
// 格式：should_[期望行为]_when_[场景条件]
test('should_return_matched_when_two_cards_have_same_pattern', () {
  // Arrange
  final engine = GameEngine();
  // Act
  final result = engine.checkMatch(CardId(1), CardId(5));
  // Assert
  expect(result, isTrue);
});
```

### 4.3 禁止的测试反模式

- 禁止测试私有方法（测试行为，不测实现）
- 禁止测试之间有状态依赖（每个测试必须独立）
- 禁止在测试中使用 `sleep()` 或 `Timer`，使用 `FakeAsync`

---

## 五、提交规范

### 5.1 Conventional Commits 格式

```
<type>(<scope>): <subject>

[optional body]

[optional footer]
```

**type 类型**：

| type | 用途 |
| :--- | :--- |
| `feat` | 新增功能 |
| `fix` | Bug 修复 |
| `docs` | 文档更新 |
| `style` | 代码格式（不影响逻辑） |
| `refactor` | 重构（不加功能不修 bug） |
| `test` | 测试相关 |
| `chore` | 构建脚本、依赖更新等 |
| `perf` | 性能优化 |

**示例**：
```
feat(game): add card flip animation with physics spring

Implements the card flip animation using a spring physics model
computed by the C++ engine via FFI.

Closes #12
```

### 5.2 禁止的提交内容

- 禁止提交格式化失败的代码（`dart format` 检查未通过）
- 禁止提交存在 `flutter analyze` 错误的代码
- 禁止提交包含调试代码的代码（`print()`, `debugPrint()` 需移除）
- 禁止在一次提交中混合多个不相关的功能

---

## 六、安全规范

### 6.1 代码安全检查

每次提交前，AI 必须自检以下项目：

- [ ] 无硬编码密码、Token、API Key
- [ ] 无 SQL 注入风险（如有数据库操作）
- [ ] 无路径遍历风险（文件操作使用安全路径）
- [ ] FFI 调用有边界检查，防止缓冲区溢出
- [ ] C++ 代码无未初始化内存使用
- [ ] 用户输入在传递给 C++ 前已验证

### 6.2 依赖安全

- `pubspec.yaml` 依赖版本使用语义化约束（如 `^1.0.0`）
- 新增依赖前检查该包的发布者和最后更新时间
- 禁止使用长期不维护（>2年无更新）的依赖

---

## 七、AI 自检清单（每次实现完成后）

```
代码质量
  [ ] 代码格式化通过（dart format）
  [ ] 静态分析通过（flutter analyze --fatal-infos）
  [ ] 所有现有测试通过
  [ ] 新功能有对应测试

工程规范
  [ ] 文件命名符合规范
  [ ] 变量/函数命名符合规范
  [ ] 无过度注释，无无效注释
  [ ] 无 TODO/FIXME 未处理项（或已在 issues 中记录）

文档更新
  [ ] ai-progress-log.md 已更新（本次改动记录）
  [ ] 如有 API 变更，相关文档已同步更新

提交准备
  [ ] 提交信息符合 Conventional Commits
  [ ] 单次提交只包含一个完整功能/修复
```
