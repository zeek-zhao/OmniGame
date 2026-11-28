# OmniGame AI 进度记录

> 本文档记录 AI Coding Agent 的所有开发活动、决策和变更。  
> **每次迭代完成后必须更新本文档。**
> 
> 格式规范：每条记录包含日期、版本、操作类型、改动摘要和影响范围。

---

## 记录模板

```markdown
### [YYYY-MM-DD] vX.X.X — <改动标题>

**类型**：feat / fix / refactor / docs / chore / test

**改动摘要**：
- 做了什么
- 为什么这样做（决策原因）

**涉及文件**：
- `path/to/file.dart`：说明改动内容

**测试状态**：
- [ ] dart format 通过
- [ ] flutter analyze 通过
- [ ] flutter test 通过（X/X 测试通过）

**待处理事项**：
- 需要跟进的问题（如有）
```

---

## 迭代记录

---

### [2026-07-30] v0.1.0 — 工程脚手架完整搭建

**类型**：chore

**改动摘要**：
- 确认所有关键决策（Docker 镜像 / MVP 游戏 / CI 平台 / C++ 时机）
- 验证 `ghcr.io/cirruslabs/flutter:3.29.0` 镜像 manifest 可访问
- 创建完整工程脚手架（50 个文件，3625 行）

**涉及文件**：
- `pubspec.yaml`：项目依赖（flutter_riverpod ^2.5.1, go_router ^14.0.0）
- `analysis_options.yaml`：严格 lint 规则，strict-casts/inference/raw-types
- `.fvm/fvm_config.json`：锁定 Flutter 3.29.0
- `.vscode/settings.json`：保存自动格式化，行宽 120
- `docker/Dockerfile.dev`：开发镜像（含 cmake/clang/ninja 工具链）
- `docker/Dockerfile`：生产多阶段镜像（builder + nginx:alpine）
- `docker/docker-compose.yml`：dev（8080）+ prod（3005）服务
- `docker/nginx.conf`：SPA 路由 + gzip + 安全响应头
- `.github/workflows/ci.yml`：format → analyze → test → build matrix
- `.github/workflows/cd.yml`：tag 触发，推送到 GHCR
- `scripts/`：format.sh / analyze.sh / test.sh / pre-commit.sh / build_all.sh
- `lib/main.dart` + `lib/app.dart`：最小可运行 Flutter 应用
- `lib/core/constants/app_constants.dart`：全局常量
- 所有目录骨架（lib/game/, ui/, services/, native/, test/）
- `README.md`：快速开始文档

**Git 提交**：`18e43fe` — chore: initialize project scaffold v0.1.0

**测试状态**：
- 无 Dart 业务代码，跳过 flutter test
- Docker manifest 验证通过 ✓
- Git 提交成功（50 files changed）✓

**待处理事项**：
- [ ] 进入 Docker 容器验证 `flutter pub get` + `flutter build web` 成功
- [ ] 开始 v0.2.0：记忆翻牌 MVP 开发

---

### [2026-07-30] v1.0.0 — 稳定版发布

**类型**：feat

**改动摘要**：
- 补充测试：UI widget 测试（6 个）、TimerService（7 个）、GameController 扩展、BoardModel 边界
- 安全自检通过（无硬编码密钥、C++ 边界检查、无调试输出）
- README.md 完整重写（架构图、快速开始、平台支持、测试状态）
- CHANGELOG.md 完整记录 v0.1.0~v1.0.0
- 版本升至 1.0.0+10
- 打 Tag v1.0.0

**涉及文件（新增 3 个，修改 6 个）**：
- `test/ui/screens_test.dart`：MenuScreen + GameScreen widget 测试（新增）
- `test/services/timer_service_test.dart`：7 个 FakeAsync 测试（新增）
- `CHANGELOG.md`：完整变更历史（新增）
- `test/game/game_controller_test.dart`：新增 won/notifyListeners/timer 测试
- `test/game/models_test.dart`：新增 matchedPairs/flipAllFaceUpDown 边界测试
- `pubspec.yaml`：1.0.0+10，新增 fake_async dev_dependency
- `README.md`：完整重写
- `docs/ai-progress-log.md`：本文件

**测试状态**：
- [x] `flutter analyze --fatal-infos`：No issues found
- [x] `dart format`：2 files changed
- [x] `flutter test test/game/ test/services/ test/ui/`：**57/57 通过**
- [x] `flutter build web --release`：✓ Built build/web

**覆盖率（按 section 计算）**：
| 文件 | 覆盖率 |
| :--- | :--- |
| game_controller.dart | 91% (53/58) |
| shuffle_engine.dart | 93% (15/16) |
| timer_service.dart | 100% (20/20) |
| match_engine.dart | 87% (7/8) |
| board_model.dart | 85% (12/14) |
| game_engine_service_ffi.dart | 81% (30/37) |

**安全自检**：
- [x] 无硬编码密钥/Token
- [x] C++ 边界检查（nullptr + 参数验证）
- [x] 无 print/debugPrint 调试输出

**Git**：Tag `v1.0.0`（annotated），提交 `3e45f5b`

**待处理事项**：
- [ ] push 到远程 GitHub 仓库，触发 CI/CD
- [ ] v1.1.0：添加连连看 / 贪吃蛇游戏

---

### [2026-08-18] v1.1.0 — 贪吃蛇模式与本地 Docker 权限

**类型**：feat / chore

**改动摘要**：
- 新增贪吃蛇游戏模式，包含移动、转向、食物、计分、撞墙结束和重玩
- 主菜单增加贪吃蛇入口
- Docker 开发环境改用宿主机 UID/GID，并把缓存与构建目录挂载到项目 `.docker/`
- 版本更新为 `1.1.0+11`

**测试状态**：
- [x] `flutter analyze --fatal-infos`：通过
- [x] `flutter test test/game/snake_controller_test.dart`：7/7 通过

**涉及文件**：
- `lib/game/snake/snake_controller.dart`
- `lib/ui/screens/snake_screen.dart`
- `lib/ui/screens/menu_screen.dart`
- `test/game/snake_controller_test.dart`
- `docker/Dockerfile.dev`
- `docker/docker-compose.yml`
- `lib/ui/widgets/game_card_widget.dart`：清理阻塞编译的历史残留实现

**提交**：待提交

**下一步**：v1.2.0 本地游戏存档。

---

### [2026-08-18] v1.2.0 — 本地游戏存档

**类型**：feat

**改动摘要**：
- 新增 `SaveService`，按模式保存最佳分数和用时
- 记忆翻牌胜利、贪吃蛇结束时自动保存
- Web 和原生平台均使用本地存储，不依赖远程服务
- 版本更新为 `1.2.0+12`

**测试状态**：
- [x] `flutter analyze --fatal-infos`：通过
- [x] 存档服务测试：6/6 通过
- [x] 存档 + UI 回归测试：13/13 通过

**涉及文件**：
- `lib/services/save_service.dart`
- `test/services/save_service_test.dart`
- `lib/ui/screens/game_screen.dart`
- `lib/ui/screens/snake_screen.dart`
- `pubspec.yaml`

**下一步**：v1.3.0 主题系统。

---

### [2026-08-18] v1.3.0 — 多主题系统

**类型**：feat

**改动摘要**：
- 新增明亮、深色、海洋三套主题预设
- 菜单中可切换主题，应用全局即时更新
- 主题选择保存到本地存储，下次启动自动恢复
- 版本更新为 `1.3.0+13`

**测试状态**：
- [x] `flutter analyze --fatal-infos`：通过
- [x] 主题控制器和页面回归测试：11/11 通过

**涉及文件**：
- `lib/core/theme/theme_controller.dart`
- `lib/app.dart`
- `lib/ui/screens/menu_screen.dart`
- `test/core/theme_controller_test.dart`
- `test/ui/screens_test.dart`
- `pubspec.yaml`

**下一步**：v1.3 完成，后续 v2.0 联机能力另行规划。

**类型**：feat

**改动摘要**：
- 生成 `android/` 和 `linux/` 平台脚手架
- Linux CMakeLists.txt 集成 C++ 原生库（自动编译 + bundle）
- FFI 服务增加 `_tryOpenLib()` 回退机制（Android/iOS 安全）
- CI 增加 `build-native` job，跨 job 传递 artifact
- 修复 Gradle 文件锁冲突（`android/.gradle/` 加入 `.gitignore`）

**涉及文件**：
- `android/`：完整 Android 平台配置（build.gradle.kts、AndroidManifest、图标）
- `linux/CMakeLists.txt`：add_subdirectory(native) + install omni_game_native.so
- `lib/services/src/game_engine_service_ffi.dart`：_tryOpenLib() 返回 null 时自动回退 Dart stub
- `.github/workflows/ci.yml`：build-native job → test job（artifact 传递）→ 构建矩阵
- `pubspec.yaml`：版本升至 0.4.0+4
- `.gitignore`：增加 android/.gradle/

**测试状态**：
- [x] `flutter analyze --fatal-infos`：No issues found
- [x] `flutter test test/game/ test/services/`：All tests passed
- [x] `dart format`：0 changed（格式已规范）
- [x] `flutter build web --release`：✓ Built build/web
- [x] `flutter build linux --release`：✓ Built bundle/omni_game，bundle/lib/omni_game_native.so 已打包
- [x] `flutter build apk --release`：✓ app-release.apk 19MB（< 50MB 目标达成）

**已知问题与解决**：
- Gradle 文件锁冲突：多个 Docker 容器并发构建共享 `/app/android/.gradle/`
  → 解决：加入 `.gitignore`，每次构建前容器内重新生成
- APK 首次构建耗时约 15 分钟（Gradle + 所有依赖下载）
  → CI 中 Gradle 缓存通过 `actions/cache` 加速（workflow 中已配置）

**Git 提交**：`b7d4979` — feat(platforms): add Android/Linux build configs v0.4.0

**待处理事项**：
- [ ] 开始 v1.0.0：质量收尾（测试覆盖率达标、安全自检、CHANGELOG）

**类型**：feat

**改动摘要**：
- 实现 C++ 洗牌（Fisher-Yates + std::mt19937_64）和配对判断
- 通过 Dart 条件导出实现平台透明：原生用 FFI，Web 用 Dart stub
- GameController/ShuffleEngine/MatchEngine 支持 GameEngineService 依赖注入

**涉及文件（新增 9 个，修改 4 个）**：
- `native/include/omnigame/game_engine.h`：C 接口声明（shuffle/match/version）
- `native/src/game_engine.cpp`：C++17 实现，Fisher-Yates + mt19937_64
- `native/CMakeLists.txt`：共享库构建，hidden visibility，-Wall -Werror
- `scripts/build_native.sh`：cmake 封装脚本
- `lib/services/game_engine_service.dart`：条件导出入口
- `lib/services/src/game_engine_service_ffi.dart`：FFI 实现，OMNIGAME_NATIVE_LIB 环境变量覆盖路径
- `lib/services/src/game_engine_service_dart.dart`：纯 Dart stub（Web/测试用）
- `lib/game/engine/shuffle_engine.dart`：注入 GameEngineService，保留 Dart fallback
- `lib/game/engine/match_engine.dart`：注入 GameEngineService，保留 Dart fallback
- `lib/game/controllers/game_controller.dart`：接受 engineService 参数，dispose 时清理
- `test/services/game_engine_service_dart_test.dart`：5 tests（stub）
- `test/services/game_engine_service_ffi_test.dart`：6 tests（C++ FFI）

**测试状态**：
- [x] `flutter analyze --fatal-infos`：No issues found
- [x] `dart format --line-length 120`：已格式化
- [x] `flutter test test/game/ test/services/`：全部通过（26 旧 + 11 新 = 37）
- [x] `flutter build web --release`：✓ Built build/web
- [x] C++ 符号验证：`nm -D` 确认 3 个符号正确导出

**已知情况**：
- FFI 实现仅在 Linux/Desktop/Mobile 生效，Web 自动回退到 Dart stub
- `.so` 不入 git（已在 .gitignore），CI 需先执行 `build_native.sh`

**Git 提交**：`82758d6` — feat(ffi): integrate C++ game engine via Dart FFI v0.3.0

**待处理事项**：
- [ ] 开始 v0.4.0：多平台构建矩阵验证（Web/APK/Linux CI）

**类型**：feat

**改动摘要**：
- 纯 Dart 实现完整游戏逻辑（无 C++），验证技术栈可行性
- AnimatedSwitcher 替代 Matrix4 翻转（规避 Docker 镜像 vector_math 问题）
- flutter create --platforms=web 补充缺失 web 模板文件

**涉及文件（新增 12 个，修改 3 个）**：
- `lib/game/models/card_model.dart`：CardModel（不可变，enum CardState）
- `lib/game/models/board_model.dart`：BoardModel（4×4，完成判断）
- `lib/game/engine/shuffle_engine.dart`：Fisher-Yates 洗牌，支持 seeded Random
- `lib/game/engine/match_engine.dart`：MatchEngine，返回 (MatchResult, BoardModel)
- `lib/services/timer_service.dart`：Stream-based 计时器
- `lib/game/controllers/game_controller.dart`：ChangeNotifier，翻牌/得分/延迟判断
- `lib/game/controllers/game_state.dart`：GamePhase 枚举
- `lib/ui/widgets/game_card_widget.dart`：AnimatedSwitcher 卡片动画
- `lib/ui/screens/game_screen.dart`：游戏主界面（4×4 网格 + 分数栏 + 胜利对话框）
- `lib/ui/screens/menu_screen.dart`：主菜单
- `lib/app.dart`：接入 MenuScreen 路由
- `test/game/models_test.dart` / `engine_test.dart` / `game_controller_test.dart`

**测试状态**：
- [x] `dart format` 通过（1 file changed）
- [x] `flutter analyze --fatal-infos` 通过（No issues found）
- [x] `flutter test test/game/` 通过（26/26）
- [x] `flutter build web --release` 通过（Built build/web，28MB）

**已知问题与解决方案**：
- `ghcr.io/cirruslabs/flutter:3.29.0` 镜像运行 `flutter test` 时存在 pub cache 会话问题
  → 解决：`pub get` 和 `flutter test` 必须在同一容器会话（`bash -c`）内执行
- `star_border.dart` 内部编译错误仅在独立容器运行时出现，同会话不受影响

**Git 提交**：`13c541f` — feat(game): implement memory card game MVP v0.2.0

**待处理事项**：
- [ ] 启动 Docker Web 服务做实际浏览器烟测（`docker compose up prod`）
- [ ] 开始 v0.3.0：将 ShuffleEngine 迁移至 C++，通过 FFI 暴露接口

---

### [2026-11-28] v1.3.0 — 新增架构设计文档（架构总纲）

**类型**：docs

**改动摘要**：
- 通读全部源码（lib 20 个 Dart 文件、native C++ 三件套、docker、CI/CD、docs）后梳理架构
- 新增 `docs/architecture.md` 作为架构总纲：分层结构图（Mermaid）、四条运行时链路
  （翻牌时序 / 贪吃蛇循环 / FFI 条件编译桥接 / CI/CD 视角）、模块职责表、数据与状态管理、
  目录速览、以及"架构现状与技术债"基线记录（6 条，含 FFI 未接线、game_state.dart 遗留、
  版本号失同步等事实）
- README 文档表新增架构设计入口

**涉及文件**：
- `docs/architecture.md`：新增（架构总纲 v1.0，基于 v1.3.0+13 / commit 8d96f99 基线）
- `README.md`：文档表新增一行
- `docs/ai-progress-log.md`：本条记录

**测试状态**：
- [ ] 纯文档变更，不涉及代码与测试（未执行，无影响）

**待处理事项**：
- [ ] 技术债跟进：组合根按平台注入 GameEngineService，打通生产路径 C++ 调用
- [ ] 技术债跟进：删除或重写 game_state.dart；统一版本号单一来源

---

## 快速状态看板

| 版本 | 状态 | 开始日期 | 完成日期 | 备注 |
| :--- | :--- | :--- | :--- | :--- |
| v0.1.0 | ✅ 完成 | 2026-07-30 | 2026-07-30 | 文档 + 工程脚手架全部完成，初始提交 18e43fe |
| v0.2.0 | ✅ 完成 | 2026-07-30 | 2026-07-30 | 记忆翻牌 MVP，26 测试通过，Web 构建 ✓，提交 13c541f |
| v0.3.0 | ✅ 完成 | 2026-07-30 | 2026-07-30 | C++ FFI 全链路验证，37 测试通过，提交 82758d6 |
| v0.4.0 | ✅ 完成 | 2026-07-30 | 2026-07-30 | 多平台构建，Linux ✓ Web ✓ APK ✓，CI 更新，提交 b7d4979 |
| v1.0.0 | ✅ 完成 | 2026-07-30 | 2026-07-30 | 稳定发布，57 测试通过，Tag v1.0.0，提交 3e45f5b |
| v0.2.0 | ⬜ 待开始 | - | - | MVP 游戏 |
| v0.3.0 | ⬜ 待开始 | - | - | C++ 集成 |
| v0.4.0 | ⬜ 待开始 | - | - | 多平台构建 |
| v1.0.0 | ⬜ 待开始 | - | - | 稳定发布 |

---

## 问题与决策日志

| 日期 | 问题描述 | 决策结论 | 决策原因 |
| :--- | :--- | :--- | :--- |
| 2026-07-30 | Docker 基础镜像选型 | ✅ `ghcr.io/cirruslabs/flutter:3.29.0` | 官方维护镜像，GHCR 拉取稳定，含完整工具链 |
| 2026-07-30 | MVP 游戏类型 | ✅ 记忆翻牌游戏（4×4） | 逻辑简单，无需图片资产，验证完整技术栈 |
| 2026-07-30 | CI/CD 平台 | ✅ GitHub Actions | 与 GitHub 仓库原生集成，Actions 生态丰富 |
| 2026-07-30 | C++ 集成时机 | ✅ v0.3.0 引入（v0.2.0 纯 Dart MVP） | 降低初期复杂度，先跑通业务逻辑再做性能优化 |

---

## 变更统计

| 迭代 | 新增文件 | 修改文件 | 删除文件 | 测试通过率 |
| :--- | :--- | :--- | :--- | :--- |
| v0.1.0 文档阶段 | 9 | 0 | 0 | N/A |
