#!/usr/bin/env bash
# 编译 C++ 原生库（在 Docker 开发容器内执行）
# 用法：./scripts/build_native.sh [Debug|Release]
# 产物：native/build/omni_game_native.so
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
NATIVE_DIR="$PROJECT_ROOT/native"
BUILD_DIR="$NATIVE_DIR/build"
BUILD_TYPE="${1:-Release}"

echo "========================================"
echo "  编译 C++ Native 库 ($BUILD_TYPE)"
echo "========================================"

cmake -S "$NATIVE_DIR" -B "$BUILD_DIR" \
    -DCMAKE_BUILD_TYPE="$BUILD_TYPE" \
    -DCMAKE_VERBOSE_MAKEFILE=OFF

cmake --build "$BUILD_DIR" --config "$BUILD_TYPE" --parallel "$(nproc)"

echo ""
echo "产物：$BUILD_DIR/omni_game_native.so"
ls -lh "$BUILD_DIR"/omni_game_native*.so 2>/dev/null || \
ls -lh "$BUILD_DIR"/omni_game_native*.dll 2>/dev/null || \
ls -lh "$BUILD_DIR"/libomni_game_native*.dylib 2>/dev/null || true

echo "========================================"
echo "  C++ 编译完成 ✓"
echo "========================================"
