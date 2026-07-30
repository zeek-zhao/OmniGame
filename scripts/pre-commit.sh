#!/usr/bin/env bash
# 提交前完整检查：格式化 → 分析 → 测试
# 用法：./scripts/pre-commit.sh
# 全部通过后才允许提交
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

cd "$PROJECT_ROOT"

echo "========================================"
echo "  OmniGame 提交前检查"
echo "========================================"

# Step 1：格式化检查（不修改文件，仅检查）
echo ""
echo "[1/3] 检查代码格式..."
dart format --set-exit-if-changed --line-length 120 lib/ test/
echo "      格式检查通过 ✓"

# Step 2：静态分析
echo ""
echo "[2/3] 静态分析..."
flutter analyze --fatal-infos
echo "      分析通过 ✓"

# Step 3：单元测试
echo ""
echo "[3/3] 运行单元测试..."
flutter test
echo "      测试通过 ✓"

echo ""
echo "========================================"
echo "  全部检查通过，可以提交！"
echo "========================================"
