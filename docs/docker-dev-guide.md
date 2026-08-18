# OmniGame Docker 开发环境指南

> 本项目**无实体设备**，所有开发、测试、构建均在 Docker 容器内完成。  
> 版本：v0.1.0 | 日期：2026-07-30

---

## 一、前置要求

宿主机只需要安装：
- **Docker** >= 24.0
- **Docker Compose** >= 2.0（通常随 Docker Desktop 一起安装）

**不需要**在宿主机安装：Flutter、Dart、Clang/GCC、CMake 等任何开发工具。

验证安装：
```bash
docker --version      # Docker version 24.x.x
docker compose version # Docker Compose version v2.x.x
```

### 本地文件与权限约束

- 项目源码、缓存、`.dart_tool` 和构建产物全部保存在本地项目目录。
- Docker Compose 不再使用匿名 named volume；缓存目录位于 `.docker/`，并由 `.gitignore` 排除。
- 开发容器默认使用宿主机 UID/GID `1000:1000`。如宿主用户不是 1000，请显式传入：

```bash
LOCAL_UID=$(id -u) LOCAL_GID=$(id -g) \
  docker compose -f docker/docker-compose.yml build dev
LOCAL_UID=$(id -u) LOCAL_GID=$(id -g) \
  docker compose -f docker/docker-compose.yml up dev -d
```

验证容器身份和本地目录权限：

```bash
docker compose -f docker/docker-compose.yml exec dev id
stat -c '%u:%g %n' .docker/pub-cache .docker/dart-tool .docker/build-cache
```

两者的 UID/GID 应一致，避免容器生成 root 文件。

---

## 二、项目镜像说明

| 镜像文件 | 用途 | 大小估计 |
| :--- | :--- | :--- |
| `docker/Dockerfile.dev` | 开发环境（含热重载，挂载源码） | ~3GB |
| `docker/Dockerfile` | 生产多阶段构建（最终产物 nginx） | 构建时 ~3GB，运行时 ~30MB |

---

## 三、日常开发工作流

### 3.1 启动开发环境

```bash
# 进入项目根目录
cd /path/to/omni_game

# 启动开发容器（后台运行）
docker compose -f docker/docker-compose.yml up dev -d

# 进入容器交互 shell
docker compose -f docker/docker-compose.yml exec dev bash
```

### 3.2 在容器内开发

```bash
# 容器内：安装/更新依赖
flutter pub get

# 容器内：运行 Flutter Web（开发模式，热重载）
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080

# 浏览器访问（宿主机）：http://localhost:8080
```

### 3.3 代码格式化与检查

```bash
# 容器内（或使用 scripts/）
dart format --line-length 120 lib/ test/
flutter analyze --fatal-infos
flutter test

# 一键执行（项目脚本）
./scripts/format.sh
./scripts/analyze.sh
./scripts/test.sh
```

### 3.4 停止开发环境

```bash
# 停止容器（不删除）
docker compose -f docker/docker-compose.yml stop dev

# 停止并删除容器（数据不丢失，因为代码挂载在宿主机）
docker compose -f docker/docker-compose.yml down
```

---

## 四、生产构建与测试

### 4.1 构建生产镜像

```bash
# 在项目根目录执行
docker build -f docker/Dockerfile -t omnigame:local .

# 查看镜像大小
docker images omnigame
```

### 4.2 运行生产镜像（预览）

```bash
docker run --rm -p 3005:80 omnigame:local

# 浏览器访问：http://localhost:3005
```

### 4.3 健康检查

```bash
# 验证容器健康状态
docker inspect --format='{{.State.Health.Status}}' <container_id>

# 预期输出：healthy
```

---

## 五、多平台构建（通过 CI 或手动）

```bash
# 在开发容器内执行

# Web 构建
flutter build web --release

# Android APK（需要 Android SDK，CI 环境处理）
flutter build apk --release

# Linux Desktop
flutter build linux --release

# 批量构建（使用脚本）
./scripts/build_all.sh
```

---

## 六、Docker Compose 服务说明

```yaml
# docker/docker-compose.yml 服务概览

services:
  dev:      # 开发环境，挂载源码，支持热重载
  prod:     # 生产预览，最终 nginx 服务
```

| 服务 | 宿主机端口 | 说明 |
| :--- | :--- | :--- |
| `dev` | 8080 | Flutter Web 开发服务器 |
| `prod` | 3005 | 生产 nginx 服务 |

---

## 七、C++ 编译（开发容器）

开发容器包含完整的 C++ 编译工具链（GCC/Clang + CMake）：

```bash
# 容器内手动编译 C++（通常由 flutter build 自动触发）
cd native
cmake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build

# 重新生成 FFI 绑定
dart run ffigen --config ffigen.yaml
```

---

## 八、常见问题

### Q: 容器内代码修改后不生效？

确认代码目录已正确挂载：
```bash
docker compose -f docker/docker-compose.yml exec dev ls /app/lib/
# 应看到你本地的文件
```

### Q: 容器启动失败，提示端口占用？

```bash
# 查看占用 8080 端口的进程
lsof -i :8080
# 或修改 docker-compose.yml 中的端口映射
```

### Q: `flutter pub get` 很慢？

开发容器配置了 `.pub-cache` volume 缓存，第一次慢是正常的，之后会利用缓存：
```yaml
# docker-compose.yml 中的缓存卷配置
volumes:
  - pub-cache:/root/.pub-cache
```

### Q: 如何查看容器内 Flutter 版本？

```bash
docker compose -f docker/docker-compose.yml exec dev flutter --version
```

### Q: 如何清理 Docker 缓存？

```bash
# 清理所有未使用的镜像、容器、网络
docker system prune

# 只清理构建缓存
docker builder prune
```

---

## 九、CI/CD 环境说明

GitHub Actions 使用独立的 runner 执行构建，不依赖本地 Docker 环境：

```yaml
# .github/workflows/ci.yml 关键步骤
- uses: subosito/flutter-action@v2
  with:
    flutter-version: '3.29.0'  # 与 FVM 锁定版本一致
    cache: true
```

触发条件：
- Push 到 `main` 或 `develop` 分支 → 触发 CI
- Push Tag `v*` → 触发 CD（构建 Docker 镜像并推送）

---

## 十、Dockerfile 速查

### 开发环境 (`docker/Dockerfile.dev`)

```dockerfile
FROM ghcr.io/cirruslabs/flutter:3.29.0

RUN apt-get update && apt-get install -y \
    cmake \
    clang \
    ninja-build \
    pkg-config \
    libgtk-3-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
EXPOSE 8080

CMD ["/bin/bash"]
```

### 生产多阶段构建 (`docker/Dockerfile`)

```dockerfile
# 阶段一：构建
FROM ghcr.io/cirruslabs/flutter:3.29.0 AS builder
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
RUN flutter build web --release

# 阶段二：运行
FROM nginx:alpine AS runtime
COPY --from=builder /app/build/web /usr/share/nginx/html
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s \
  CMD wget -qO- http://localhost/ || exit 1
CMD ["nginx", "-g", "daemon off;"]
```
