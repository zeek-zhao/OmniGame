#!/usr/bin/env bash
# 运行所有单元测试（含覆盖率报告）
# 用法：./scripts/test.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

echo "==> 运行单元测试..."
flutter test --coverage

echo "==> 测试通过 ✓"
echo "==> 覆盖率报告已生成至 coverage/lcov.info"
