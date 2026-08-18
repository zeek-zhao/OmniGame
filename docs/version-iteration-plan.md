# OmniGame 版本迭代计划

> 版本：v0.1.0 | 日期：2026-07-30  
> 所有迭代均基于 Docker 环境开发和验证，无需实体设备。

---

## 版本规划概览

```
v0.1.0  ──▶  v0.2.0  ──▶  v0.3.0  ──▶  v1.0.0
  │              │              │              │
 基础工程       MVP 游戏      C++ 集成      稳定发布
 搭建完毕      可运行版       性能优化      全平台覆盖
```

---

## v0.1.0 —— 工程基础搭建

**目标**：搭建完整工程脚手架，让 Docker 环境和 CI/CD 跑通

**状态**：🔵 进行中

### 交付清单

- [ ] 初始化 Flutter 项目（使用 FVM 锁定 Flutter 3.29.0）
- [ ] 配置 `analysis_options.yaml` 代码分析规则
- [ ] 配置 `.vscode/settings.json` 自动格式化
- [ ] 编写 `docker/Dockerfile.dev`（开发环境）
- [ ] 编写 `docker/Dockerfile`（生产多阶段构建）
- [ ] 编写 `docker/docker-compose.yml`
- [ ] 配置 `.github/workflows/ci.yml`（持续集成）
- [ ] 配置 `.github/workflows/cd.yml`（持续部署）
- [ ] 编写 `scripts/format.sh` / `analyze.sh` / `test.sh`
- [ ] 在 Docker 内验证 `flutter build web` 成功
- [ ] 完成 docs/ 目录所有文档
- [ ] 初始化 Git 仓库，建立 `main` 和 `develop` 分支

**完成标准**：
- Docker 开发容器启动成功
- `flutter build web` 在容器内执行无报错
- CI 流水线运行通过
- 所有 docs 文档就绪

**版本号**：`0.1.0+1`

---

## v0.2.0 —— MVP 游戏（记忆翻牌）

**目标**：完整的记忆翻牌游戏，纯 Dart 实现，在 Docker Web 环境可玩

**状态**：⬜ 待开始

### 交付清单

**游戏核心（Dart）**
- [ ] 棋盘数据模型（`lib/game/models/board_model.dart`）
- [ ] 洗牌算法（`lib/game/engine/shuffle_engine.dart`）
- [ ] 配对逻辑（`lib/game/controllers/game_controller.dart`）
- [ ] 计时器服务（`lib/services/timer_service.dart`）
- [ ] 分数系统

**Flutter UI**
- [ ] 主菜单页面（`lib/ui/screens/menu_screen.dart`）
- [ ] 游戏页面（`lib/ui/screens/game_screen.dart`）
- [ ] 卡片 Widget（含翻转动画）
- [ ] 分数/计时器面板
- [ ] 胜利画面

**测试**
- [ ] 洗牌算法单元测试（覆盖率 ≥ 80%）
- [ ] 配对逻辑单元测试（覆盖率 ≥ 80%）
- [ ] 游戏 Widget 测试
- [ ] E2E 测试（TC-GAME-001 ~ TC-GAME-008）全部通过

**完成标准**：
- 游戏在 Docker Web 环境完整可玩
- 所有 P0 测试用例通过
- `flutter analyze` 零警告
- 代码格式化通过

**版本号**：`0.2.0+2`

---

## v0.3.0 —— C++ 核心集成

**目标**：将游戏核心逻辑迁移至 C++，验证 FFI 全链路

**状态**：⬜ 待开始

### 交付清单

**C++ 核心**
- [ ] 初始化 `native/` 目录和 `CMakeLists.txt`
- [ ] C++ 洗牌算法（`native/src/game_engine.cpp`）
- [ ] C++ 配对逻辑
- [ ] FFI 桥接接口（`native/src/bridge/ffi_bridge.cpp`）
- [ ] 配置 `ffigen.yaml`，生成 Dart 绑定

**Dart 侧集成**
- [ ] `lib/services/game_engine_service.dart`（封装 FFI 调用）
- [ ] 事件驱动通信（NativeCallable）
- [ ] 替换原有 Dart 纯实现，接入 C++ 版本

**测试**
- [ ] C++ 单元测试（GTest）
- [ ] FFI 链路测试（TC-FFI-001 ~ TC-FFI-003）
- [ ] 性能基准测试（TC-PERF-001 ~ TC-PERF-002）
- [ ] 回归测试：所有 v0.2.0 游戏测试仍通过

**完成标准**：
- C++ 与 Dart 通信链路在 Docker 内验证通过
- 游戏逻辑迁移后游戏功能不退化
- FFI 调用延迟 < 1ms

**版本号**：`0.3.0+3`

---

## v0.4.0 —— 多平台构建验证

**目标**：验证 Android / Linux / Windows 多平台构建（通过 CI）

**状态**：⬜ 待开始

### 交付清单

- [ ] Android 构建配置（`android/`）
- [ ] Linux Desktop 构建配置
- [ ] Windows 构建配置（CI runner 支持）
- [ ] 修复各平台构建差异
- [ ] `scripts/build_all.sh` 完善
- [ ] CI 矩阵构建（Web / APK / Linux）全部通过
- [ ] APK 包体积优化（< 50MB）

**完成标准**：
- CI 中 Web / APK / Linux 三个平台构建全部成功
- 各平台构建产物可下载和验证

**版本号**：`0.4.0+4`

---

## v1.0.0 —— 稳定版发布

**目标**：达到可对外发布的质量标准

**状态**：⬜ 待开始

### 交付清单

**质量保证**
- [ ] 测试覆盖率达标（游戏逻辑 ≥ 80%，整体 ≥ 70%）
- [ ] 所有 E2E 测试用例通过（24/24）
- [ ] 性能测试通过（帧率、内存指标达标）
- [ ] 安全自检通过（无硬编码密钥，无 OWASP Top 10 漏洞）

**文档完善**
- [ ] README.md 完整（快速开始 + 架构图）
- [ ] CHANGELOG.md 完整（v0.1.0 ~ v1.0.0 所有变更）
- [ ] ai-progress-log.md 完整记录所有迭代

**发布流程**
- [ ] Push Tag `v1.0.0`
- [ ] CD 自动构建 Docker 镜像并推送
- [ ] Release Notes 发布

**版本号**：`1.0.0+10`

---

## 后续迭代方向（v1.x）

| 版本 | 方向 | 说明 |
| :--- | :--- | :--- |
| v1.1.0 | 更多游戏类型 | ✅ 已实现贪吃蛇；连连看列入后续扩展 |
| v1.2.0 | 游戏存档 | ✅ 本地存档；跨端同步列入 v2.0 |
| v1.3.0 | 主题系统 | ✅ 明亮、深色、海洋三套主题并持久化 |
| v2.0.0 | 联机对战 | WebSocket 多人游戏 |

---

## 迭代执行规则

1. **不跳版本开发**：必须完成当前版本所有交付清单才能进入下一版本
2. **文档先行**：每个功能开发前，先在 [ai-progress-log.md](./ai-progress-log.md) 中记录计划
3. **完成即提交**：每个交付清单项完成后立即提交（Conventional Commits）
4. **测试不欠债**：不允许"先实现，后补测试"，测试必须与实现同步
5. **Docker 验证**：每个版本必须在 Docker 环境中完整验证，不依赖宿主机环境
