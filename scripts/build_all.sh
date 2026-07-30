#!/usr/bin/env bash
# 批量构建所有支持的平台
# 注意：在具备对应工具链的环境（或 CI）中执行
# 用法：./scripts/build_all.sh [web|apk|linux|all]
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

TARGET="${1:-all}"

build_web() {
    echo "==> 构建 Flutter Web..."
    flutter build web --release
    echo "    Web 构建完成：build/web/"
}

build_apk() {
    echo "==> 构建 Android APK..."
    flutter build apk --release
    echo "    APK 构建完成：build/app/outputs/flutter-apk/"
}

build_linux() {
    echo "==> 构建 Linux Desktop..."
    flutter build linux --release
    echo "    Linux 构建完成：build/linux/"
}

echo "========================================"
echo "  OmniGame 批量构建 (target: $TARGET)"
echo "========================================"

flutter pub get

case "$TARGET" in
    web)   build_web ;;
    apk)   build_apk ;;
    linux) build_linux ;;
    all)
        build_web
        build_apk
        build_linux
        ;;
    *)
        echo "未知 target: $TARGET"
        echo "可用选项：web | apk | linux | all"
        exit 1
        ;;
esac

echo ""
echo "========================================"
echo "  构建完成！"
echo "========================================"
