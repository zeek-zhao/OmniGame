# OmniGame

> **"One Code, Everywhere"** — Flutter + C++ 跨平台游戏框架

[![CI](https://github.com/YOUR_USERNAME/omni_game/actions/workflows/ci.yml/badge.svg)](https://github.com/YOUR_USERNAME/omni_game/actions/workflows/ci.yml)

## 技术栈

| 层次 | 技术 | 说明 |
| :--- | :--- | :--- |
| UI 层 | Flutter 3.29.0 (Dart) | 跨平台 UI，动画，手势 |
| 通信桥接 | Dart FFI + ffi 包 | C++ ↔ Dart 高性能调用 |
| 游戏引擎 | C++ 17 | Fisher-Yates 洗牌，std::mt19937_64 |
| 容器化 | Docker + docker-compose | 全程无需本地安装工具链 |
| CI/CD | GitHub Actions | 格式化→分析→测试→多平台构建→镜像发布 |

## 架构概览

```
┌─────────────────────────────────────────────┐
│           表现层 - Flutter (Dart)            │
│  MenuScreen │ GameScreen │ GameCardWidget    │
├─────────────────────────────────────────────┤
│          游戏逻辑层                           │
│  GameController │ ShuffleEngine │ MatchEngine│
├─────────────────────────────────────────────┤
│   服务层（条件导出：原生 FFI / Web Dart stub） │
│  GameEngineService │ TimerService            │
├─────────────────────────────────────────────┤
│          C++ 原生层（非 Web 平台）             │
│  omnigame_shuffle │ omnigame_check_match     │
└─────────────────────────────────────────────┘
```

## 支持平台

| 平台 | 状态 | 说明 |
| :--- | :--- | :--- |
| Web | ✅ | Dart stub，flutter build web |
| Linux Desktop | ✅ | C++ FFI，flutter build linux |
| Android | ✅ | Dart stub（NDK 暂未集成），flutter build apk (19MB) |
| iOS / macOS / Windows | ⚙️ | 架构支持，待 CI 验证 |

## 快速开始（全程 Docker，无需本地安装 Flutter）

### 开发模式

```bash
# 1. 启动开发容器
docker compose -f docker/docker-compose.yml up dev -d

# 2. 进入容器
docker compose -f docker/docker-compose.yml exec dev bash

# 3. 安装依赖并启动（容器内）
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080

# 4. 浏览器访问
open http://localhost:8080
```

### 生产预览

```bash
docker compose -f docker/docker-compose.yml up prod
# 访问 http://localhost:3005
```

### 编译 C++ 原生库（Linux Desktop / CI）

```bash
# 在 omnigame-dev 容器内
./scripts/build_native.sh Release
# 产物：native/build/omni_game_native.so
```

## 提交前检查（在容器内执行）

```bash
./scripts/pre-commit.sh
# 等价于：
dart format --line-length 120 lib/ test/
flutter analyze --fatal-infos
flutter test
```

## 测试

```bash
# 全量单测（需先编译 .so）
OMNIGAME_NATIVE_LIB=native/build/omni_game_native.so flutter test --coverage

# 覆盖率统计
lcov --summary coverage/lcov.info
```

当前测试状态（v1.0.0）：
- **51 个单元/widget 测试全部通过**
- 游戏逻辑覆盖率：87–93%（CardModel/BoardModel/Engine/Controller）
- TimerService 覆盖率：100%

## 项目文档

| 文档 | 内容 |
| :--- | :--- |
| [完整方案](docs/project-overview.md) | 架构设计、技术选型、目录结构 |
| [编码规范](docs/coding-standards.md) | 命名规则、注释要求、禁忌事项 |
| [AI 实现框架](docs/ai-implementation-framework.md) | AI 工作流、决策框架、自检清单 |
| [版本迭代计划](docs/version-iteration-plan.md) | v0.1.0 ~ v1.0.0 路线图 |
| [E2E 测试清单](docs/e2e-test-checklist.md) | 24 个测试用例分类 |
| [Docker 指南](docs/docker-dev-guide.md) | 开发环境操作手册 |
| [AI 进度记录](docs/ai-progress-log.md) | 迭代历史和变更记录 |

## 版本路线图

| 版本 | 状态 | 目标 |
| :--- | :--- | :--- |
| v0.1.0 | ✅ | 工程基础搭建 |
| v0.2.0 | ✅ | 记忆翻牌 MVP（纯 Dart） |
| v0.3.0 | ✅ | C++ FFI 核心集成 |
| v0.4.0 | ✅ | 多平台构建验证（Web/APK/Linux） |
| **v1.0.0** | **✅** | **稳定版发布** |
| v1.1.0 | ⬜ | 更多游戏类型（连连看、贪吃蛇） |
