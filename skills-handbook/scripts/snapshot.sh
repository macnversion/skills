#!/usr/bin/env bash
#
# snapshot.sh — 扫描各 AI 平台实际安装的 skills，生成 snapshots/*.md 快照
#
# 设计原则：
#   - 只覆盖写入 skills-handbook/snapshots/，绝不碰 inventory.md 和 cheatsheets/
#   - 幂等：重复运行只刷新 snapshots
#   - 真实安装事实以机器扫描为准，人写的批注/速查在其它文件
#
# 用法：
#   bash skills-handbook/scripts/snapshot.sh        # 扫描所有平台并写文件
#   bash skills-handbook/scripts/snapshot.sh list   # 仅终端打印，不写文件
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
SNAP_DIR="$REPO_ROOT/skills-handbook/snapshots"
MODE="${1:-write}"

GEN_TIME="$(date '+%Y-%m-%d %H:%M:%S %z')"

# 各平台 skills 安装目录（与 platforms.md 保持一致；可用同名环境变量覆盖）
CLAUDE_MARKET="$REPO_ROOT/.claude-plugin/marketplace.json"
OPENCODE_DIR="${OPENCODE_DIR:-$HOME/.config/opencode/skills}"
ANTIGRAVITY_DIR="${ANTIGRAVITY_DIR:-$HOME/.gemini/antigravity/skills}"
CODEX_DIR="${CODEX_DIR:-$HOME/.codex/skills}"
ZCODE_USER_DIR="${ZCODE_USER_DIR:-$HOME/.zcode/skills}"
ZCODE_PLUGINS_DIR="${ZCODE_PLUGINS_DIR:-$HOME/.zcode/cli/plugins/cache}"
CLAUDE_LOCAL_DIR="${CLAUDE_LOCAL_DIR:-$HOME/.claude/skills}"
DSH_USER_DIR="${DSH_USER_DIR:-$HOME/.dsh/skills}"
DSH_PROJECT_DIR="${DSH_PROJECT_DIR:-$REPO_ROOT/.dsh/skills}"
AGENTS_USER_DIR="${AGENTS_USER_DIR:-$HOME/.agents/skills}"
AGENTS_PROJECT_DIR="${AGENTS_PROJECT_DIR:-$REPO_ROOT/.agents/skills}"

# ---- 收集目录下的 skill 文件夹名到全局数组 SKILLS ----
SKILLS=()
collect_dir() {
  SKILLS=()
  local d="$1"
  [[ -d "$d" ]] || return 0
  # 同时收录真实目录(-type d)和符号链接(-type l)；跳过以 . 开头的隐藏项（如 .system）
  while IFS= read -r p; do
    local b; b="$(basename "$p")"
    [[ "$b" == .* ]] && continue
    SKILLS+=("$b")
  done < <(find "$d" -mindepth 1 -maxdepth 1 \( -type d -o -type l \) 2>/dev/null | sort)
}

# ---- 安全打印 SKILLS 数组（空数组时不触发 set -u）----
for_list() {
  ((${#SKILLS[@]})) || { echo "  (无)"; return; }
  local s
  for s in "${SKILLS[@]}"; do echo "  - $s"; done
}

# ---- 渲染一个 skill 行到 stdout（自动标注符号链接）----
render_skill() {
  local name="$1" location="$2"
  if [[ -L "$location" ]]; then
    local target
    target="$(readlink "$location")"
    printf -- '- **%s** 🔗 `%s` → `%s`\n' "$name" "$location" "$target"
  else
    printf -- '- **%s** — `%s`\n' "$name" "$location"
  fi
}

# ============================================================
# DeepSeek Harness (DSH) —— 项目级 + 用户级 skills 根目录
# ============================================================
gen_dsh() {
  local out="$SNAP_DIR/dsh.md"
  {
    echo "# DeepSeek Harness (DSH) · 已安装 Skills 快照"
    echo ""
    echo "> 自动生成：\`$GEN_TIME\` · 来源：\`bash skills-handbook/scripts/snapshot.sh\`"
    echo "> DSH 按以下顺序扫描本地 skills；仅识别一级目录 \`<name>/SKILL.md\` 或扁平 \`<name>.md\`。"
    echo ""
    echo "## 项目级 \`.dsh/skills/\`"
    echo ""
    echo "目录：\`$DSH_PROJECT_DIR\`"
    echo ""
    collect_dir "$DSH_PROJECT_DIR"
    if ((${#SKILLS[@]})); then
      local s
      for s in "${SKILLS[@]}"; do render_skill "$s" "$DSH_PROJECT_DIR/$s"; done
    else
      echo "_（无）_"
    fi
    echo ""
    echo "## 项目级 \`.agents/skills/\`"
    echo ""
    echo "目录：\`$AGENTS_PROJECT_DIR\`"
    echo ""
    collect_dir "$AGENTS_PROJECT_DIR"
    if ((${#SKILLS[@]})); then
      local s
      for s in "${SKILLS[@]}"; do render_skill "$s" "$AGENTS_PROJECT_DIR/$s"; done
    else
      echo "_（无）_"
    fi
    echo ""
    echo "## 用户级 \`~/.dsh/skills/\`"
    echo ""
    echo "目录：\`$DSH_USER_DIR\`"
    echo ""
    collect_dir "$DSH_USER_DIR"
    if ((${#SKILLS[@]})); then
      local s
      for s in "${SKILLS[@]}"; do render_skill "$s" "$DSH_USER_DIR/$s"; done
    else
      echo "_（无）_"
    fi
    echo ""
    echo "## 用户级 \`~/.agents/skills/\`"
    echo ""
    echo "目录：\`$AGENTS_USER_DIR\`"
    echo ""
    collect_dir "$AGENTS_USER_DIR"
    if ((${#SKILLS[@]})); then
      local s
      for s in "${SKILLS[@]}"; do render_skill "$s" "$AGENTS_USER_DIR/$s"; done
    else
      echo "_（无）_"
    fi
    echo ""
    echo "> 说明：DSH 内置/插件提供的 skills（office、univer、bcdp-browser、computer-use、dsh-doc 等）来自各插件包，不在此扫描范围。"
    echo ""
  } > "$out"
  echo "  ✓ $out"
}

# ============================================================
# Claude Code —— marketplace.json 白名单 + ~/.claude 本地
# ============================================================
gen_claude_code() {
  local out="$SNAP_DIR/claude-code.md"
  {
    echo "# Claude Code · 已安装 Skills 快照"
    echo ""
    echo "> 自动生成：\`$GEN_TIME\` · 来源：\`bash skills-handbook/scripts/snapshot.sh\`"
    echo "> Claude Code 通过 marketplace 插件白名单加载，仓库内 \`skills/\` 不会自动可见。"
    echo ""
    echo "## 白名单（本仓库 marketplace.json）"
    echo ""
    echo "源文件：\`.claude-plugin/marketplace.json\`"
    echo ""
    if [[ -f "$CLAUDE_MARKET" ]] && command -v python3 >/dev/null; then
      local count
      count=$(python3 -c "import json;print(len(json.load(open('$CLAUDE_MARKET')).get('plugins',[])))" 2>/dev/null || echo "?")
      echo "共 **$count** 个已注册插件："
      echo ""
      echo "| Skill | 描述 | Source |"
      echo "|-------|------|--------|"
      python3 - <<PY 2>/dev/null || echo "_（解析失败）_"
import json
d = json.load(open("$CLAUDE_MARKET"))
for p in d.get("plugins", []):
    name = p.get("name", "?")
    desc = p.get("description", "")
    src  = p.get("source", "?")
    print(f"| \`{name}\` | {desc} | \`{src}\` |")
PY
      echo ""
    else
      echo "_（未找到 marketplace.json 或 python3，跳过）_"
      echo ""
    fi

    echo "## 本地用户目录 ~/.claude/skills/"
    echo ""
    collect_dir "$CLAUDE_LOCAL_DIR"
    if ((${#SKILLS[@]})); then
      local s
      for s in "${SKILLS[@]}"; do render_skill "$s" "$CLAUDE_LOCAL_DIR/$s"; done
    else
      echo "_（无本地安装）_"
    fi
    echo ""
  } > "$out"
  echo "  ✓ $out"
}

# ============================================================
# OpenCode —— ~/.config/opencode/skills/
# ============================================================
gen_opencode() {
  local out="$SNAP_DIR/opencode.md"
  collect_dir "$OPENCODE_DIR"
  {
    echo "# OpenCode · 已安装 Skills 快照"
    echo ""
    echo "> 自动生成：\`$GEN_TIME\` · 目录：\`$OPENCODE_DIR\`"
    echo ""
    if ((${#SKILLS[@]})); then
      echo "共 **${#SKILLS[@]}** 个："
      echo ""
      local s
      for s in "${SKILLS[@]}"; do render_skill "$s" "$OPENCODE_DIR/$s"; done
    else
      echo "_（目录不存在或为空：未安装任何 skill）_"
    fi
    echo ""
  } > "$out"
  echo "  ✓ $out"
}

# ============================================================
# Codex —— ~/.codex/skills/
# ============================================================
gen_codex() {
  local out="$SNAP_DIR/codex.md"
  collect_dir "$CODEX_DIR"
  {
    echo "# Codex · 已安装 Skills 快照"
    echo ""
    echo "> 自动生成：\`$GEN_TIME\` · 目录：\`$CODEX_DIR\`"
    echo ""
    if ((${#SKILLS[@]})); then
      echo "共 **${#SKILLS[@]}** 个："
      echo ""
      local s
      for s in "${SKILLS[@]}"; do render_skill "$s" "$CODEX_DIR/$s"; done
    else
      echo "_（目录不存在或为空：未安装任何 skill）_"
    fi
    echo ""
  } > "$out"
  echo "  ✓ $out"
}

# ============================================================
# ZCode —— ~/.zcode/skills/ + ~/.zcode/cli/plugins/cache/*/skills/
# ============================================================
gen_zcode() {
  local out="$SNAP_DIR/zcode.md"
  collect_dir "$ZCODE_USER_DIR"
  {
    echo "# ZCode · 已安装 Skills 快照"
    echo ""
    echo "> 自动生成：\`$GEN_TIME\`"
    echo ""
    echo "## 用户自建/手装 skills"
    echo ""
    echo "目录：\`$ZCODE_USER_DIR\`"
    echo ""
    if ((${#SKILLS[@]})); then
      local s
      for s in "${SKILLS[@]}"; do render_skill "$s" "$ZCODE_USER_DIR/$s"; done
    else
      echo "_（无）_"
    fi
    echo ""

    echo "## 插件市场安装的 skills"
    echo ""
    echo "目录：\`$ZCODE_PLUGINS_DIR\`（按 \`<plugin>/<version>/skills/<name>\` 组织）"
    echo ""
    if [[ -d "$ZCODE_PLUGINS_DIR" ]]; then
      # 找出所有 skills 目录
      local skdirs=()
      while IFS= read -r line; do
        skdirs+=("$line")
      done < <(find "$ZCODE_PLUGINS_DIR" -type d -name skills 2>/dev/null | sort)

      local skdir
      for skdir in "${skdirs[@]}"; do
        local rel="${skdir#$ZCODE_PLUGINS_DIR/}"
        echo "### \`$rel\`"
        echo ""
        collect_dir "$skdir"
        if ((${#SKILLS[@]})); then
          local s
          for s in "${SKILLS[@]}"; do render_skill "$s" "$skdir/$s"; done
        else
          echo "_（无）_"
        fi
        echo ""
      done
    else
      echo "_（无插件缓存）_"
      echo ""
    fi
  } > "$out"
  echo "  ✓ $out"
}

# ============================================================
# Antigravity —— ~/.gemini/antigravity/skills/
# ============================================================
gen_antigravity() {
  local out="$SNAP_DIR/antigravity.md"
  collect_dir "$ANTIGRAVITY_DIR"
  {
    echo "# Antigravity · 已安装 Skills 快照"
    echo ""
    echo "> 自动生成：\`$GEN_TIME\` · 目录：\`$ANTIGRAVITY_DIR\`"
    echo ""
    if ((${#SKILLS[@]})); then
      echo "共 **${#SKILLS[@]}** 个："
      echo ""
      local s
      for s in "${SKILLS[@]}"; do render_skill "$s" "$ANTIGRAVITY_DIR/$s"; done
    else
      echo "_（目录不存在或为空：未安装任何 skill）_"
    fi
    echo ""
  } > "$out"
  echo "  ✓ $out"
}

# ============================================================
# 主流程
# ============================================================
main() {
  echo "🔍 扫描各平台 skills，生成快照 → $SNAP_DIR"
  echo "   生成时间：$GEN_TIME"
  echo ""
  if [[ "$MODE" == "write" ]]; then
    mkdir -p "$SNAP_DIR"
    gen_dsh
    gen_claude_code
    gen_opencode
    gen_codex
    gen_zcode
    gen_antigravity
    echo ""
    echo "✅ 完成。inventory.md / cheatsheets/ 未被修改。"
  elif [[ "$MODE" == "list" ]]; then
    echo "[DSH project .dsh] $DSH_PROJECT_DIR"
    collect_dir "$DSH_PROJECT_DIR"; for_list
    echo "[DSH project .agents] $AGENTS_PROJECT_DIR"
    collect_dir "$AGENTS_PROJECT_DIR"; for_list
    echo "[DSH user ~/.dsh] $DSH_USER_DIR"
    collect_dir "$DSH_USER_DIR"; for_list
    echo "[DSH user ~/.agents] $AGENTS_USER_DIR"
    collect_dir "$AGENTS_USER_DIR"; for_list
    echo "[Claude Code 白名单]"
    if [[ -f "$CLAUDE_MARKET" ]]; then
      python3 - "$CLAUDE_MARKET" <<'PY' 2>/dev/null || echo "  (跳过)"
import json, sys
d = json.load(open(sys.argv[1]))
for p in d.get("plugins", []):
    print("  -", p["name"])
PY
    else
      echo "  (跳过)"
    fi
    echo "[OpenCode] $OPENCODE_DIR"
    collect_dir "$OPENCODE_DIR"; for_list
    echo "[Codex] $CODEX_DIR"
    collect_dir "$CODEX_DIR"; for_list
    echo "[ZCode user] $ZCODE_USER_DIR"
    collect_dir "$ZCODE_USER_DIR"; for_list
    echo "[Antigravity] $ANTIGRAVITY_DIR"
    collect_dir "$ANTIGRAVITY_DIR"; for_list
  else
    echo "用法: $0 [write|list]"; exit 1
  fi
}

main "$@"
