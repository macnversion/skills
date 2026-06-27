#!/usr/bin/env bash
# ============================================================
# create-skill.sh — 交互式 Skill 创建脚本
# 用途：提示用户输入信息，自动创建 Skill 目录结构 + 生成 SKILL.md 骨架
# 用法：bash create-skill.sh
# ============================================================
set -euo pipefail

# --- 颜色定义 ---

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# --- 辅助函数 ---

info() {
  echo -e "${CYAN}[信息]${NC} $1"
}

success() {
  echo -e "${GREEN}[完成]${NC} $1"
}

prompt() {
  local varname="$1"
  local question="$2"
  local default="${3:-}"
  local display_default=""
  if [[ -n "$default" ]]; then
    display_default=" (默认：$default)"
  fi
  echo -ne "${YELLOW}$question$display_default：${NC}"
  read -r input
  if [[ -z "$input" && -n "$default" ]]; then
    eval "$varname=\"\$default\""
  else
    eval "$varname=\"\$input\""
  fi
}

# --- 欢迎 ---

echo ""
echo "========================================"
echo "  Skill 创建向导"
echo "========================================"
echo ""
echo "本脚本将引导你创建一个新的 Agent Skill。"
echo "按 Ctrl+C 可随时退出。"
echo ""

# --- 步骤 1：基本信息 ---

info "步骤 1/4：输入基本信息"

prompt SKILL_NAME "请输入 Skill 名称（hyphen-case，如 my-skill）" ""
if [[ -z "$SKILL_NAME" ]]; then
  echo "错误：Skill 名称不能为空" >&2
  exit 1
fi

# 校验名称格式：只允许小写字母、数字、连字符
if [[ ! "$SKILL_NAME" =~ ^[a-z0-9][a-z0-9-]*[a-z0-9]$ ]] && [[ ! "$SKILL_NAME" =~ ^[a-z0-9]$ ]]; then
  echo "错误：名称格式不正确。只允许小写字母、数字和连字符，且不能以连字符开头或结尾" >&2
  exit 1
fi

prompt SKILL_DESC "请输入 Skill 描述（公式：做什么 + 什么时候用 + 触发关键词 + 边界）" ""

# --- 步骤 2：目录选择 ---

info "步骤 2/4：选择需要的目录"

echo ""
echo "可选目录："
echo "  1) scripts/     — 确定性脚本"
echo "  2) references/  — 补充上下文文档"
echo "  3) assets/      — 输出模板、配置等资源"
echo ""

prompt DIR_CHOICES "请输入需要的目录编号（空格分隔，如 1 2 3）" "1 2 3"

# 解析选择
NEED_SCRIPTS=false
NEED_REFERENCES=false
NEED_ASSETS=false

for choice in $DIR_CHOICES; do
  case "$choice" in
    1) NEED_SCRIPTS=true ;;
    2) NEED_REFERENCES=true ;;
    3) NEED_ASSETS=true ;;
    *) echo "警告：忽略无效选择 $choice" ;;
  esac
done

# --- 步骤 3：工具权限 ---

info "步骤 3/4：配置工具权限（可选）"

prompt ALLOWED_TOOLS "请输入预批准的工具列表（空格分隔，如 Read Write Bash，留空表示不限制）" ""

# --- 步骤 4：确认 ---

info "步骤 4/4：确认创建"

echo ""
echo "即将创建以下结构："
echo ""
echo "  $SKILL_NAME/"
echo "  ├── SKILL.md"
if [[ "$NEED_SCRIPTS" == "true" ]]; then
  echo "  └── scripts/"
fi
if [[ "$NEED_REFERENCES" == "true" ]]; then
  echo "  └── references/"
fi
if [[ "$NEED_ASSETS" == "true" ]]; then
  echo "  └── assets/"
fi
echo ""

prompt CONFIRM "确认创建？（y/n）" "y"

if [[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]]; then
  echo "已取消。"
  exit 0
fi

# --- 创建目录结构 ---

SKILL_DIR="$SKILL_NAME"

# 检查目录是否已存在
if [[ -d "$SKILL_DIR" ]]; then
  echo "错误：目录 $SKILL_DIR 已存在" >&2
  exit 1
fi

mkdir -p "$SKILL_DIR"

if [[ "$NEED_SCRIPTS" == "true" ]]; then
  mkdir -p "$SKILL_DIR/scripts"
fi

if [[ "$NEED_REFERENCES" == "true" ]]; then
  mkdir -p "$SKILL_DIR/references"
fi

if [[ "$NEED_ASSETS" == "true" ]]; then
  mkdir -p "$SKILL_DIR/assets"
fi

success "目录结构已创建"

# --- 生成 SKILL.md 骨架 ---

# 构建 allowed-tools 行
ALLOWED_TOOLS_LINE=""
if [[ -n "$ALLOWED_TOOLS" ]]; then
  ALLOWED_TOOLS_LINE="allowed-tools: $ALLOWED_TOOLS"
fi

# 构建外移引用表
EXTERNAL_REFS=""
if [[ "$NEED_REFERENCES" == "true" ]]; then
  EXTERNAL_REFS="${EXTERNAL_REFS}| 详细参考 | [references/REFERENCE.md](references/REFERENCE.md) | 补充说明 |
"
fi
if [[ "$NEED_ASSETS" == "true" ]]; then
  EXTERNAL_REFS="${EXTERNAL_REFS}| 输出模板 | [assets/](assets/) | 模板和资源 |
"
fi

# 构建目录速查行
DIR_TABLE=""
DIR_TABLE="${DIR_TABLE}| \`SKILL.md\` | 元数据 + 核心指令 | ✅ 必需 |
"
if [[ "$NEED_SCRIPTS" == "true" ]]; then
  DIR_TABLE="${DIR_TABLE}| \`scripts/\` | 确定性脚本 | 可选 |
"
fi
if [[ "$NEED_REFERENCES" == "true" ]]; then
  DIR_TABLE="${DIR_TABLE}| \`references/\` | 补充上下文文档 | 可选 |
"
fi
if [[ "$NEED_ASSETS" == "true" ]]; then
  DIR_TABLE="${DIR_TABLE}| \`assets/\` | 输出模板、配置等资源 | 可选 |
"
fi

cat > "$SKILL_DIR/SKILL.md" << SKILL_EOF
---
name: $SKILL_NAME
description: >-
  $SKILL_DESC
$ALLOWED_TOOLS_LINE
---

# $SKILL_NAME

## 概述

[在此填写：这个 Skill 解决什么问题，核心能力是什么，与现有方案的区别。]

## 快速参考

| 项目 | 说明 |
|------|------|
| **用途** | [一句话概括] |
| **输入** | [接受什么输入] |
| **输出** | [产生什么输出] |
| **前置条件** | [需要什么环境/依赖] |

## 目录结构

| 路径 | 用途 | 必需 |
|------|------|------|
$DIR_TABLE

## 步骤化指令

### 步骤 1：[步骤名称]

[在此填写具体操作。]

**判断条件**：

- 如果 [条件 A] → 执行 [操作 A]
- 如果 [条件 B] → 执行 [操作 B]
- 默认 → 执行 [默认操作]

### 步骤 2：[步骤名称]

[在此填写具体操作。]

### 步骤 3：[步骤名称]

[在此填写具体操作。]

## 常见陷阱

- ⚠️ **[陷阱名称]**：[错误做法]
  - **为什么**：[原因说明]
  - **正确做法**：[应该怎么做]

- ⚠️ **[陷阱名称]**：[错误做法]
  - **为什么**：[原因说明]
  - **正确做法**：[应该怎么做]

- ⚠️ **[陷阱名称]**：[错误做法]
  - **为什么**：[原因说明]
  - **正确做法**：[应该怎么做]

## 示例

### 示例 1：[场景描述]

**输入**：
\`\`\`
[示例输入内容]
\`\`\`

**输出**：
\`\`\`
[示例输出内容]
\`\`\`

## 外移引用

| 资源 | 路径 | 用途 |
|------|------|------|
$EXTERNAL_REFS
SKILL_EOF

success "SKILL.md 骨架已生成"

# --- 完成 ---

echo ""
echo "========================================"
echo "  ✅ Skill 创建完成！"
echo "========================================"
echo ""
echo "下一步："
echo "  1. 编辑 $SKILL_DIR/SKILL.md，按注释填入实际内容"
if [[ "$NEED_SCRIPTS" == "true" ]]; then
  echo "  2. 在 $SKILL_DIR/scripts/ 中添加需要的脚本"
fi
if [[ "$NEED_REFERENCES" == "true" ]]; then
  echo "  3. 在 $SKILL_DIR/references/ 中添加参考文档"
fi
if [[ "$NEED_ASSETS" == "true" ]]; then
  echo "  4. 在 $SKILL_DIR/assets/ 中添加模板和资源"
fi
echo ""
echo "参考："
echo "  - 最佳实践指南：guide/good-skill-practice.md"
echo "  - 完整模板示例：skill-template/"
echo ""
