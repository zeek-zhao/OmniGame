# OmniGame 完整技术方案

> 版本：v0.1.0 | 日期：2026-07-30 | 状态：草稿

---

## 一、项目概述

**OmniGame** 是一个基于 Flutter + C++ 混合架构的跨平台游戏工程框架，目标是以一套代码覆盖 Android、iOS、Windows、macOS、Linux、Web 六端，并通过 Docker 实现环境一致性验证和持续集成交付。

### 核心目标

1. **性能**：C++ 承载游戏逻辑核心，保证多端一致的高性能表现
2. **效率**：Flutter UI 层提供卓越的跨平台开发效率
3. **工程化**：完备的代码规范、版本管理、CI/CD 体系
4. **可验证**：所有测试和构建均可在 Docker 环境中复现，不依赖实体设备

---

## 二、整体架构

### 2.1 架构全景

```mermaid
graph TD
    subgraph "表现层 - Flutter (Dart)"
        UI["UI & 游戏渲染\nWidgets / Canvas"]
        SM["状态管理\nRiverpod / Provider"]
        SA["服务代理\n调用 C++ 功能"]
    end

    subgraph "通信层 - 双向桥接"
        FFI["dart:ffi\n高性能同步/异步调用"]
        PC["Platform Channel\n(Pigeon)\n系统 API 调用"]
        ES["事件流\nStreams / NativeCallable"]
    end

    subgraph "核心层 - C++ Native"
        GE["游戏引擎\n物理 / 碰撞 / AI"]
        RM["资源管理\n加载 / 解码 / 缓存"]
        NIO["网络 / IO\n多线程处理"]
    end

    SA -- "调用" --> FFI
    SA -- "系统请求" --> PC
    ES -- "事件推送" --> SM

    FFI -- "数据传递" --> GE
    PC -- "系统调用" --> RM
    GE -- "状态/数据更新" --> ES
```

### 2.2 技术选型矩阵

| 层次 | 技术 | 职责 | 核心理由 |
| :--- | :--- | :--- | :--- |
| UI 层 | Flutter (Dart) | 界面、动画、手势 | 跨平台 UI 开发效率最优 |
| 桥接层 | Dart FFI | Flutter ↔ C++ 高频调用 | 几乎零开销，性能远超 Channel |
| 桥接层 | Pigeon | 系统 API 类型安全调用 | 生成类型安全代码，消除样板代码 |
| 逻辑层 | C++ | 物理/AI/资源等密集计算 | 一次编写，多端一致极致性能 |
| 容器层 | Docker | 开发/测试/构建环境 | 环境一致性，无需本地安装工具链 |
| CI/CD | GitHub Actions | 自动化构建/测试/发布 | 持续集成交付流水线 |

---

## 三、项目目录结构

```
omni_game/
├── .fvm/                            # FVM Flutter 版本锁定
│   └── flutter_sdk -> <版本路径>
│
├── .github/
│   └── workflows/
│       ├── ci.yml                   # 持续集成
│       └── cd.yml                   # 持续部署
│
├── .vscode/
│   ├── settings.json                # 保存自动格式化等配置
│   └── extensions.json              # 推荐插件
│
├── docs/                            # 项目文档（本目录）
│   ├── requirements/                # 需求文档
│   ├── project-overview.md          # 完整方案（本文件）
│   ├── e2e-test-checklist.md        # E2E 测试清单
│   ├── ai-implementation-framework.md # AI 实现框架
│   ├── version-iteration-plan.md    # 版本迭代计划
│   ├── ai-essential-files.md        # AI 必读文件列表
│   ├── coding-standards.md          # 编码规范
│   ├── docker-dev-guide.md          # Docker 开发指南
│   └── ai-progress-log.md           # AI 进度记录
│
├── native/                          # ★ C++ 核心代码
│   ├── CMakeLists.txt
│   ├── include/
│   │   └── omnigame/
│   │       ├── physics_engine.h
│   │       ├── asset_loader.h
│   │       └── game_types.h
│   ├── src/
│   │   ├── physics_engine.cpp
│   │   ├── asset_loader.cpp
│   │   └── bridge/
│   │       └── ffi_bridge.cpp       # FFI 对外暴露的 C 接口
│   └── third_party/                 # 第三方 C++ 库（如 Box2D）
│
├── lib/
│   ├── main.dart
│   ├── bindings/                    # ★ ffigen 自动生成，勿手改
│   │   └── native_bindings.dart
│   ├── core/
│   │   ├── constants/               # 全局常量
│   │   ├── themes/                  # 主题/样式
│   │   └── utils/                   # 工具函数
│   ├── game/
│   │   ├── engine/                  # 游戏循环、帧调度
│   │   ├── models/                  # 数据模型（纯 Dart）
│   │   └── controllers/             # 状态控制器
│   ├── ui/
│   │   ├── screens/                 # 页面级 Widget
│   │   ├── widgets/                 # 通用组件
│   │   └── adapters/                # 平台差异适配
│   └── services/                    # 封装 C++ 通信的服务类
│       └── physics_service.dart
│
├── test/                            # 单元测试
│   ├── game/
│   └── services/
├── integration_test/                # 集成测试（在 Docker 内运行）
│
├── assets/
│   ├── images/
│   ├── audio/
│   └── fonts/
│
├── docker/
│   ├── Dockerfile                   # 生产多阶段镜像
│   ├── Dockerfile.dev               # 开发环境镜像
│   ├── docker-compose.yml           # 服务编排
│   └── nginx.conf                   # SPA 路由配置
│
├── scripts/
│   ├── format.sh                    # 一键格式化
│   ├── analyze.sh                   # 静态分析
│   ├── test.sh                      # 运行测试
│   └── build_all.sh                 # 批量构建
│
├── ffigen.yaml                      # ffigen 配置
├── pubspec.yaml
├── analysis_options.yaml            # Dart 静态分析规则
└── README.md
```

---

## 四、关键技术实现要点

### 4.1 C++ 导出规范（必须遵守）

所有需要被 Dart 调用的 C++ 函数，必须使用以下修饰：

```cpp
extern "C" __attribute__((visibility("default"))) __attribute__((used))
float calculate_physics(float input_a, float input_b) {
    // ...
}
```

- `extern "C"`：防止 C++ 名字修饰，保证 Dart 按函数名找到符号
- `visibility("default")`：确保符号在动态库中可见
- `used`：告知编译器不能优化掉此函数

### 4.2 内存管理原则

- **谁分配，谁释放**：C++ 分配的内存由 C++ 管理；Dart 分配的由 GC 管理
- 大数据（纹理、音频）使用零拷贝技术，避免跨边界复制
- C++ 侧不持有 Dart 对象的持久引用，防止野指针

### 4.3 事件驱动通信模型

```
C++ 完成计算
    │
    ▼
通过 NativeCallable / Dart_PostCObject_DL 推送到 ReceivePort
    │
    ▼
Dart 侧 Stream 接收事件（非阻塞）
    │
    ▼
通过状态管理更新 Flutter UI
```

### 4.4 构建工具链

- Flutter 3.38+ 使用 `package_ffi` 模板 + `hook/build.dart` 统一管理 C++ 编译
- 使用 `ffigen` 从 C 头文件自动生成 Dart 绑定，禁止手写 FFI 绑定
- FVM 锁定 Flutter SDK 版本，团队统一一致

---

## 五、Docker 环境架构

> 无实体设备，全部开发/测试/构建在 Docker 内完成。

### 5.1 镜像层次

```
cirrusci/flutter:3.29.0 (基础镜像)
    ├── Dockerfile.dev   → 开发环境（含 C++ 工具链、热重载）
    └── Dockerfile       → 生产镜像（多阶段，最终产物 nginx:alpine）
```

### 5.2 端口规划

| 用途 | 容器端口 | 宿主机端口 |
| :--- | :--- | :--- |
| 开发热重载服务 | 8080 | 8080 |
| 生产预览 | 80 | 3005 |
| Dart Observatory | 8181 | 8181 |

### 5.3 CI/CD 流水线

```
代码推送
    │
    ├─ Push to main/develop ──▶ CI：格式检查 → 分析 → 测试 → 多平台构建
    │
    └─ Push Tag v* ──────────▶ CD：Docker 镜像构建 → 推送镜像仓库
```

---

## 六、MVP 游戏功能

首个可交付原型以**记忆翻牌游戏**为目标（4×4 卡片匹配）：

- 验证目标：完整技术栈 C++ ↔ FFI ↔ Flutter ↔ Docker 全链路跑通
- C++ 实现：棋盘初始化、洗牌算法、匹配逻辑
- Dart 实现：游戏状态控制器、翻牌动画
- Flutter UI：卡片网格、得分面板、计时器
- Docker 验证：在容器内构建 Flutter Web 并通过浏览器访问

---

## 七、非功能性需求

| 类别 | 要求 |
| :--- | :--- |
| 性能 | 游戏帧率 ≥ 60fps（Web 端 ≥ 30fps） |
| 代码质量 | `flutter analyze` 零警告，测试覆盖率 ≥ 70% |
| 构建可重复性 | 同一代码在 Docker 内多次构建产物一致 |
| 文档 | 每次功能迭代同步更新 ai-progress-log.md |
| 格式规范 | 提交前必须通过 `dart format` + `flutter analyze` |
