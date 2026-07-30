# OmniGame AI 实现必读文件列表

> 每次开始新的开发任务前，AI Coding Agent **必须**按优先级顺序阅读本清单中的文件。
> 
> 版本：v0.1.0 | 日期：2026-07-30

---

## 第一级：必读（每次开始工作前）

这些文件定义了项目的基本规则，任何代码改动前都必须了解。

| # | 文件路径 | 核心内容 | 阅读重点 |
| :- | :--- | :--- | :--- |
| 1 | `docs/coding-standards.md` | 代码规范、命名规则、注释要求 | 所有编码约定 |
| 2 | `docs/ai-implementation-framework.md` | AI 工作流、决策框架、自检清单 | 工作流程和质量标准 |
| 3 | `docs/ai-progress-log.md` | 历史改动记录、当前进度 | 了解现状，避免重复工作 |
| 4 | `docs/version-iteration-plan.md` | 版本计划、当前迭代目标 | 明确当前任务范围 |

---

## 第二级：任务相关（按任务类型选读）

### 开始新功能开发

| 文件 | 原因 |
| :--- | :--- |
| `docs/requirements/README.md` | 理解需求背景和约束 |
| `docs/project-overview.md` | 理解架构和技术选型 |
| `pubspec.yaml` | 了解现有依赖，避免重复引入 |

### 涉及 C++ / FFI 的工作

| 文件 | 原因 |
| :--- | :--- |
| `native/include/omnigame/*.h` | 现有 C++ 接口定义 |
| `native/CMakeLists.txt` | 构建配置，添加新文件需更新 |
| `ffigen.yaml` | ffigen 配置，接口变更后需重新生成绑定 |
| `lib/bindings/native_bindings.dart` | 现有 Dart 绑定（勿手改） |

### 涉及 Docker / CI/CD 的工作

| 文件 | 原因 |
| :--- | :--- |
| `docs/docker-dev-guide.md` | Docker 环境使用指南 |
| `docker/Dockerfile.dev` | 开发环境构建方式 |
| `docker/docker-compose.yml` | 服务编排配置 |
| `.github/workflows/ci.yml` | CI 流程，不可破坏现有检查 |

### 编写测试

| 文件 | 原因 |
| :--- | :--- |
| `docs/e2e-test-checklist.md` | E2E 测试清单和测试用例 |
| `test/` 目录下现有测试 | 了解测试风格和模式 |

### 版本发布

| 文件 | 原因 |
| :--- | :--- |
| `pubspec.yaml` | 版本号更新 |
| `CHANGELOG.md` | 变更日志更新 |
| `docs/ai-progress-log.md` | 迭代总结记录 |

---

## 第三级：参考资料（需要时查阅）

| 文件 | 内容 |
| :--- | :--- |
| `analysis_options.yaml` | Dart 分析规则详情 |
| `.vscode/settings.json` | 编辑器配置 |
| `scripts/format.sh` | 格式化脚本实现 |
| `scripts/build_all.sh` | 多平台构建脚本 |
| `.github/workflows/cd.yml` | CD 部署流程 |

---

## 关键规则速查

在读完必读文件之前，以下规则必须牢记：

```
❶ 开发环境 = Docker 容器，宿主机不安装 Flutter/C++ 工具链
❷ 每次代码改动后必须：dart format → flutter analyze → flutter test
❸ 每次提交必须遵循 Conventional Commits 格式
❹ 每次迭代完成后更新 docs/ai-progress-log.md
❺ 不超出当前版本迭代的功能范围
❻ Dart 绑定文件 lib/bindings/native_bindings.dart 禁止手动修改
❼ 禁止在 UI 线程执行阻塞操作
❽ C++ 对外函数必须使用 extern "C" + visibility("default") + used
```

---

## 文件依赖关系图

```
docs/
├── requirements/README.md          ◀── 需求基线（最高优先级）
│
├── project-overview.md             ◀── 架构参考
│       └── 依赖 requirements/
│
├── coding-standards.md             ◀── 所有代码的规范基础
│
├── ai-implementation-framework.md  ◀── AI 工作流程
│       └── 引用 coding-standards.md
│
├── e2e-test-checklist.md           ◀── 测试验收标准
│       └── 引用 project-overview.md
│
├── version-iteration-plan.md       ◀── 任务范围边界
│
├── docker-dev-guide.md             ◀── 开发环境操作手册
│
└── ai-progress-log.md              ◀── 动态更新的进度记录
        └── 每次迭代后更新
```
