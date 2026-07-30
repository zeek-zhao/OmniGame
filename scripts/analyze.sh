#!/usr/bin/env bash
# 运行静态分析，任何错误都视为失败
# 用法：./scripts/analyze.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

echo "==> 静态分析..."
flutter analyze --fatal-infos

echo "==> 分析通过 ✓"
