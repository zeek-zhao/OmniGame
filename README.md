# OmniGame

> **"One Code, Everywhere"** — Flutter + C++ 跨平台游戏框架

[![CI](https://github.com/zeek-zhao/OmniGame/actions/workflows/ci.yml/badge.svg)](https://github.com/zeek-zhao/OmniGame/actions/workflows/ci.yml)

## 技术栈

| 层次 | 技术 |
| :--- | :--- |
| UI | Flutter 3.29.0 (Dart) |
| 游戏逻辑核心 | C++ 17（v0.3.0 引入） |
| 通信桥接 | Dart FFI + Pigeon |
| 容器化 | Docker + docker-compose |
| CI/CD | GitHub Actions |

## 快速开始（Docker，无需本地安装 Flutter）

```bash
# 1. 启动开发容器
docker compose -f docker/docker-compose.yml up dev -d

# 2. 进入容器
docker compose -f docker/docker-compose.yml exec dev bash

# 3. 安装依赖并启动
flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080

# 4. 浏览器访问 http://localhost:8080
```

## 生产预览

```bash
docker compose -f docker/docker-compose.yml up prod
# 访问 http://localhost:3005
```

## 提交前检查

```bash
# 在容器内执行
./scripts/pre-commit.sh
```

## 项目文档

| 文档 | 内容 |
| :--- | :--- |
| [架构设计](docs/architecture.md) | 分层结构、运行时链路、技术债基线 |
| [完整方案](docs/project-overview.md) | 架构设计和技术选型 |
| [编码规范](docs/coding-standards.md) | 命名规则、注释要求、禁忌事项 |
| [AI 实现框架](docs/ai-implementation-framework.md) | AI 工作流和决策框架 |
| [版本迭代计划](docs/version-iteration-plan.md) | v0.1.0 ~ v1.3.0 路线图 |
| [E2E 测试清单](docs/e2e-test-checklist.md) | 24 个测试用例 |
| [Docker 指南](docs/docker-dev-guide.md) | 开发环境操作手册 |
| [AI 进度记录](docs/ai-progress-log.md) | 迭代历史和变更记录 |

当前验证状态：**71/71 测试通过**，`flutter analyze --fatal-infos` 通过，Web release 构建通过。

## 版本路线图

| 版本 | 状态 | 目标 |
| :--- | :--- | :--- |
| v0.1.0 | ✅ | 工程基础搭建 |
| v0.2.0 | ✅ | 记忆翻牌 MVP（纯 Dart） |
| v0.3.0 | ✅ | C++ 核心集成 |
| v0.4.0 | ✅ | 多平台构建验证 |
| v1.0.0 | ✅ | 稳定版发布 |
| v1.1.0 | ✅ | 贪吃蛇模式 |
| v1.2.0 | ✅ | 本地游戏存档 |
| **v1.3.0** | **✅** | **多主题和深色模式** |
