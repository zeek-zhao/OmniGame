# Changelog

All notable changes to OmniGame are documented here.

Format: [Semantic Versioning](https://semver.org/), based on [Keep a Changelog](https://keepachangelog.com/).

---

## [1.3.0] — 2026-08-18

### Added
- `ThemeController`：明亮、深色、海洋三套主题预设
- 主题选择持久化到本地存储
- 菜单主题选择器，切换后全局 Material 主题即时更新
- 4 个主题控制器测试

### Changed
- 版本更新为 `1.3.0+13`
- widget 测试通过 `ThemeScope` 注入主题状态

### Verified
- `flutter analyze --fatal-infos`: 通过
- 主题和页面回归测试：11/11 通过

---

## [1.2.0] — 2026-08-18

### Added
- `SaveService`：按游戏模式保存最佳分数和用时
- Web 使用 localStorage，原生平台使用本地偏好存储
- 记忆翻牌和贪吃蛇结束时自动保存最佳记录
- 6 个存档服务测试

### Changed
- 版本更新为 `1.2.0+12`
- `SaveService` 使用惰性平台初始化，页面测试无需预先配置平台 channel

### Verified
- `flutter analyze --fatal-infos`: 通过
- 存档与 UI 回归测试：13/13 通过

---

## [1.1.0] — 2026-08-18

### Added
- `SnakeController`: 12×20 默认棋盘、移动、转向、吃食物、计分和撞墙结束
- `SnakeScreen`: 贪吃蛇棋盘、方向控制、分数和重玩入口
- 主菜单新增“贪吃蛇”模式入口
- 7 个贪吃蛇核心逻辑测试
- Docker 开发容器支持宿主机 UID/GID

### Changed
- 开发容器的 pub cache、`.dart_tool` 和 build 目录改为宿主机 `.docker/` 目录挂载
- 版本更新为 `1.1.0+11`

### Verified
- `flutter analyze --fatal-infos`: 通过
- 贪吃蛇单测：7/7 通过

---

## [1.0.0] — 2026-07-30

### Added
- `test/ui/screens_test.dart`: Widget tests for MenuScreen and GameScreen (5 tests)
- `test/game/models_test.dart`: Additional BoardModel tests (`count_matched_pairs`, `not_change_matched_on_flipAllFaceUpDown`)
- `test/services/timer_service_test.dart`: 7 TimerService tests using `fake_async`
- `test/game/game_controller_test.dart`: Extended with won detection, notifyListeners, custom timer injection tests
- `fake_async: ^1.3.1` to dev_dependencies

### Changed
- `pubspec.yaml`: version bumped to `1.0.0+10`
- `README.md`: Complete rewrite with architecture diagram, quick start, test status, platform support table

### Test status
- 51/51 tests pass
- Game logic coverage: 87–93% ✅
- TimerService coverage: 100% ✅

---

## [0.4.0] — 2026-07-30

### Added
- `android/`: Full Android platform scaffold (build.gradle.kts, AndroidManifest, icons, Kotlin runner)
- `linux/`: Linux Desktop scaffold with native lib CMake integration
- `linux/CMakeLists.txt`: `add_subdirectory(native)` + `install(TARGETS omni_game_native)` bundles `.so`
- `scripts/build_native.sh`: CMake build wrapper

### Changed
- `.github/workflows/ci.yml`: Added `build-native` job, artifact passing to test job, `OMNIGAME_NATIVE_LIB` env
- `pubspec.yaml`: version `0.4.0+4`
- `lib/services/src/game_engine_service_ffi.dart`: `_tryOpenLib()` returns null on failure (safe fallback)
- `.gitignore`: Added `android/.gradle/` to prevent Gradle lock conflicts

### Fixed
- Gradle file lock conflict when multiple Docker containers share the build directory

### Verified builds
- `flutter build web`: ✓ 28MB
- `flutter build linux`: ✓ bundle/lib/omni_game_native.so 17KB bundled
- `flutter build apk`: ✓ 19.3MB (< 50MB target)

---

## [0.3.0] — 2026-07-30

### Added
- `native/include/omnigame/game_engine.h`: C interface (`omnigame_shuffle`, `omnigame_check_match`, `omnigame_version`)
- `native/src/game_engine.cpp`: C++17 Fisher-Yates shuffle (std::mt19937_64), match check
- `native/CMakeLists.txt`: Shared library, hidden symbol visibility, `-Wall -Werror`
- `lib/services/game_engine_service.dart`: Conditional export (FFI native / Dart stub for Web)
- `lib/services/src/game_engine_service_ffi.dart`: DynamicLibrary + calloc, `OMNIGAME_NATIVE_LIB` env override
- `lib/services/src/game_engine_service_dart.dart`: Pure Dart fallback for Web
- `test/services/game_engine_service_ffi_test.dart`: 6 FFI integration tests
- `test/services/game_engine_service_dart_test.dart`: 5 Dart stub tests
- `ffi: ^2.1.0` to dependencies

### Changed
- `lib/game/engine/shuffle_engine.dart`: Inject `GameEngineService`, keep Dart fallback
- `lib/game/engine/match_engine.dart`: Inject `GameEngineService`, keep Dart fallback
- `lib/game/controllers/game_controller.dart`: Accept + dispose `GameEngineService`

### Verified
- C++ symbols: `nm -D omni_game_native.so | grep omnigame` (3 symbols)
- `flutter analyze`: No issues
- All 37 tests pass

---

## [0.2.0] — 2026-07-30

### Added
- `lib/game/models/card_model.dart`: Immutable `CardModel` + `CardState` enum
- `lib/game/models/board_model.dart`: Immutable `BoardModel` (4×4, completion detection)
- `lib/game/engine/shuffle_engine.dart`: Fisher-Yates shuffle with seeded `Random`
- `lib/game/engine/match_engine.dart`: `MatchEngine` returning `(MatchResult, BoardModel)`
- `lib/services/timer_service.dart`: Stream-based countdown timer
- `lib/game/controllers/game_controller.dart`: `ChangeNotifier`, flip/score/evaluation logic
- `lib/ui/widgets/game_card_widget.dart`: `AnimatedSwitcher` scale-flip animation
- `lib/ui/screens/game_screen.dart`: 4×4 grid + score bar + victory dialog
- `lib/ui/screens/menu_screen.dart`: Entry point with navigation
- `web/`: Flutter Web platform template (index.html, icons, manifest.json)
- 26 unit tests (models × 10, engine × 10, controller × 6)

### Changed
- `lib/app.dart`: Wire `MenuScreen` as home

### Verified
- `flutter test test/game/`: 26/26 passed
- `flutter build web`: ✓ Built build/web (28MB)

---

## [0.1.0] — 2026-07-30

### Added
- `pubspec.yaml`: Flutter 3.29.0, Dart ≥3.3.0, flutter_riverpod, go_router, ffi
- `analysis_options.yaml`: Strict lint rules (strict-casts, strict-inference)
- `.fvm/fvm_config.json`: Lock Flutter 3.29.0
- `.vscode/settings.json`: Format-on-save, line-length 120
- `docker/Dockerfile.dev`: Development image (flutter + cmake/clang/ninja)
- `docker/Dockerfile`: Multi-stage production build (builder + nginx:alpine)
- `docker/docker-compose.yml`: `dev` (8080) + `prod` (3005) services
- `docker/nginx.conf`: SPA routing + gzip + security headers
- `.github/workflows/ci.yml`: format → analyze → test → build matrix
- `.github/workflows/cd.yml`: Tag-triggered Docker push to GHCR
- `scripts/`: format.sh, analyze.sh, test.sh, pre-commit.sh, build_all.sh, build_native.sh
- `native/`: C++ source directory scaffold
- `docs/`: 9 project documents (requirements, architecture, standards, CI guide, etc.)
- `README.md`: Initial project documentation
