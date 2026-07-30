# ============================================================
# OmniGame 生产镜像 — 多阶段构建
# 阶段一：使用 Flutter 镜像构建 Web 产物
# 阶段二：使用轻量 nginx:alpine 提供服务
# ============================================================

# ---- 阶段一：构建器 ----------------------------------------
FROM ghcr.io/cirruslabs/flutter:3.29.0 AS builder

WORKDIR /app

# 先复制依赖清单，利用 Docker 层缓存
# 依赖未变时跳过 pub get
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

# 复制源码并构建
COPY . .
RUN flutter build web --release --dart-define=ENV=production

# ---- 阶段二：运行时 ----------------------------------------
FROM nginx:alpine AS runtime

# 安装 wget 用于健康检查
RUN apk add --no-cache wget

# 复制构建产物
COPY --from=builder /app/build/web /usr/share/nginx/html

# 自定义 Nginx 配置（支持 SPA 客户端路由）
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -qO- http://localhost/ || exit 1

CMD ["nginx", "-g", "daemon off;"]
