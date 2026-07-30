# OmniGame 原始需求文档

> 本目录整合自 `ref/1` ~ `ref/4` 的原始讨论记录，经整理、去重、优化后形成正式需求基线。

---

## 一、项目定位

| 项目属性 | 内容 |
| :--- | :--- |
| **项目名称** | OmniGame |
| **核心理念** | **"One Code, Everywhere"** —— 一套代码，覆盖全端 |
| **技术栈** | Flutter (Dart) + C++ (Native Core) + Docker |
| **通信桥梁** | Dart FFI + Platform Channel (Pigeon) |
| **支持平台** | Android、iOS、Windows、macOS、Linux、Web |
| **部署方式** | Docker 容器化验证 + CI/CD 自动化 |
| **开发环境** | 全程基于 Docker，无需宿主机安装 Flutter/C++ 工具链 |

---

## 二、核心架构需求

### 2.1 技术分层

```
┌─────────────────────────────────────────────┐
│           表现层 - Flutter (Dart)            │
│  UI & 动画 | 状态管理 | 平台适配 | 服务代理  │
├─────────────────────────────────────────────┤
│          通信层 - 双向桥接                   │
│   dart:ffi (高性能同步/异步) | Pigeon (系统API) │
├─────────────────────────────────────────────┤
│          核心层 - C++ Native                 │
│   游戏引擎 | 物理/碰撞 | 资源管理 | 网络IO  │
└─────────────────────────────────────────────┘
```

**分工原则**：
- Flutter 负责 UI、动画、用户交互，追求开发效率与跨平台一致性
- C++ 负责游戏物理、AI 计算、资源解码等性能密集型任务
- 两层之间通过 Dart FFI 高效调用，性能远优于 Platform Channel

### 2.2 通信架构

| 通信场景 | 技术方案 | 适用范围 |
| :--- | :--- | :--- |
| Flutter → C++ 高频调用 | `dart:ffi` | 物理计算、AI 寻路、数学运算 |
| C++ → Flutter 事件推送 | `NativeCallable` / `SendPort` | 游戏状态更新、帧数据推送 |
| 系统 API 调用 | Platform Channel (Pigeon) | 电池、震动、权限等系统服务 |
| 大数据传输 | 零拷贝 `Uint8List` 视图 | 纹理、音频缓冲区 |

**核心原则**：事件驱动，C++ 向 Flutter 推送，禁止 Flutter 轮询。

---

## 三、项目结构需求

```
omni_game/
├── .fvm/                          # FVM Flutter 版本锁定
├── .github/workflows/             # CI/CD 流水线
│   ├── ci.yml
│   └── cd.yml
├── .vscode/
│   ├── settings.json              # 编辑器统一配置（保存自动格式化）
│   └── extensions.json            # 推荐插件列表
├── native/                        # ★ C++ 核心代码
│   ├── CMakeLists.txt
│   ├── include/omnigame/
│   ├── src/
│   │   └── bridge/ffi_bridge.cpp  # FFI 暴露的 C 接口
│   └── third_party/               # 第三方 C++ 库
├── lib/
│   ├── main.dart
│   ├── bindings/                  # ★ ffigen 自动生成的 Dart 绑定
│   ├── core/                      # 常量 / 主题 / 工具函数
│   ├── game/                      # 游戏逻辑（平台无关）
│   │   ├── engine/                # 游戏循环
│   │   ├── models/                # 数据模型
│   │   └── controllers/           # 状态控制
│   ├── ui/                        # Flutter UI 层
│   │   ├── screens/
│   │   ├── widgets/
│   │   └── adapters/              # 平台适配层
│   └── services/                  # 服务层（封装 C++ 通信）
├── test/                          # 单元测试
├── integration_test/              # 集成测试
├── assets/                        # 图片、音效等资源
├── docker/
│   ├── Dockerfile                 # 生产多阶段构建
│   ├── Dockerfile.dev             # 开发环境镜像
│   └── docker-compose.yml
├── scripts/
│   ├── format.sh
│   ├── analyze.sh
│   └── build_all.sh
├── ffigen.yaml                    # ffigen 配置
├── pubspec.yaml
├── analysis_options.yaml          # Dart 代码分析规则
└── README.md
```

---

## 四、代码规范需求

### 4.1 格式化与静态分析

- 使用 `dart format` 统一格式化，行宽 120 字符
- 保存时自动格式化（VS Code / Cursor 配置）
- `analysis_options.yaml` 基于 `package:flutter_lints/flutter.yaml`
- 提交前必须通过 `flutter analyze --fatal-infos`

### 4.2 版本管理

- **Flutter SDK**：通过 FVM 锁定版本，当前目标 `3.29.0`
- **语义化版本**：SemVer 2.0.0，`pubspec.yaml` 格式 `MAJOR.MINOR.PATCH+BUILD`
- **Git 工作流**：`main`（稳定）/ `develop`（集成）/ `feature/*`（功能）/ `fix/*`（修复）

---

## 五、Docker 环境需求

> **重要**：当前阶段无实体设备，**所有开发、测试均基于 Docker 环境**。

### 5.1 开发场景

- `docker/Dockerfile.dev`：包含 Flutter SDK + Dart + C++ 编译工具链
- `docker-compose.yml` 提供一键启动开发环境，端口映射 `8080`
- 代码通过 Volume 挂载，支持热重载

### 5.2 生产/测试场景

- 多阶段构建：阶段一编译 Flutter Web，阶段二使用 `nginx:alpine` 提供服务
- 暴露端口 `3005:80`，附带健康检查
- 所有平台构建（Web、APK、Linux、Windows）通过 CI/CD 自动化完成

### 5.3 CI/CD

- **触发**：Push 到 `main`/`develop` 分支，或 PR 到 `main`
- **流程**：代码格式检查 → 静态分析 → 单元测试 → 多平台构建
- **发布**：Push Tag `v*` 时触发 Docker 镜像构建并推送

---

## 六、初期游戏功能需求

以最小可行产品（MVP）为目标，选择逻辑清晰的休闲游戏类型：

- 推荐类型：连连看、记忆翻牌、贪吃蛇
- 游戏核心逻辑（棋盘建模、碰撞、AI）由 C++ 实现
- 游戏 UI、动画、手势交互由 Flutter 实现
- 首个游戏原型验证完整技术栈（C++ ↔ FFI ↔ Flutter ↔ Docker）

---

## 七、参考来源

| 文件 | 主要内容 |
| :--- | :--- |
| `ref/1` | Flutter + C++ 混合方案，FFI 集成详解，工程项目结构 |
| `ref/2` | 架构优化，通信层设计，线程模型，数据流模式 |
| `ref/3` | 代码规范体系，版本管理，Docker 容器化，CI/CD 流水线 |
| `ref/4` | 游戏类型选择，Docker 容器化快速验证，多阶段构建 |
