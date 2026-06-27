#!/usr/bin/env bash
# ============================================================
# validate.sh — 文件校验脚本
# 用途：校验目标文件是否存在、是否为空、扩展名是否匹配
# 用法：bash validate.sh <文件路径> [预期扩展名]
# 示例：bash validate.sh report.json json
#       bash validate.sh output.csv
# 退出码：0 = 校验通过，1 = 校验失败
# ============================================================
set -euo pipefail

# --- 参数检查 ---

if [[ $# -lt 1 ]]; then
  echo "用法：bash validate.sh <文件路径> [预期扩展名]"
  echo "示例：bash validate.sh report.json json"
  exit 1
fi

FILE_PATH="$1"
EXPECTED_EXT="${2:-}"

ERRORS=0

# --- 校验 1：文件是否存在 ---

if [[ ! -f "$FILE_PATH" ]]; then
  echo "[失败] 文件不存在：$FILE_PATH"
  ERRORS=$((ERRORS + 1))
  # 文件不存在时无需继续后续检查
  echo ""
  echo "校验结果：失败（${ERRORS} 项错误）"
  exit 1
fi

echo "[通过] 文件存在：$FILE_PATH"

# --- 校验 2：文件是否为空 ---

if [[ ! -s "$FILE_PATH" ]]; then
  echo "[失败] 文件为空：$FILE_PATH"
  ERRORS=$((ERRORS + 1))
else
  FILE_SIZE=$(wc -c < "$FILE_PATH" | tr -d ' ')
  echo "[通过] 文件非空：${FILE_SIZE} 字节"
fi

# --- 校验 3：扩展名是否匹配（可选） ---

if [[ -n "$EXPECTED_EXT" ]]; then
  # 提取文件扩展名（去掉点号，转小写）
  ACTUAL_EXT="${FILE_PATH##*.}"
  ACTUAL_EXT=$(echo "$ACTUAL_EXT" | tr '[:upper:]' '[:lower:]')

  EXPECTED_EXT_LOWER=$(echo "$EXPECTED_EXT" | tr '[:upper:]' '[:lower:]')

  if [[ "$ACTUAL_EXT" != "$EXPECTED_EXT_LOWER" ]]; then
    echo "[失败] 扩展名不匹配：期望 .${EXPECTED_EXT_LOWER}，实际 .${ACTUAL_EXT}"
    ERRORS=$((ERRORS + 1))
  else
    echo "[通过] 扩展名匹配：.${ACTUAL_EXT}"
  fi
fi

# --- 汇总 ---

echo ""
if [[ $ERRORS -eq 0 ]]; then
  echo "校验结果：通过"
  exit 0
else
  echo "校验结果：失败（${ERRORS} 项错误）"
  exit 1
fi
