#!/usr/bin/env bash
# 格式化所有 Dart 代码
# 用法：./scripts/format.sh
# 在 Docker 容器内执行
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

echo "==> 格式化 Dart 代码 (行宽 120)..."
dart format --line-length 120 lib/ test/

echo "==> 格式化完成 ✓"
