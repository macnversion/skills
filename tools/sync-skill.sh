#!/usr/bin/env bash
#
# sync-skill.sh — 外部 skill 同步工具（Vendor 方式，零 git 历史污染）
#
# 设计原则：
#   1. 不污染 git 历史 —— 只下载目标子目录快照，不把上游 .git 拉进本项目
#   2. 保护本地修改   —— 更新前自动备份本地副本到 .skill-backups/，本地改动不丢
#   3. 单一信源       —— 所有外部 skill 来源记录在 skill-sources.json
#
# 用法：
#   ./tools/sync-skill.sh list                      # 列出所有已登记的外部 skill
#   ./tools/sync-skill.sh status                    # 检查每个 skill 本地 vs 上游差异
#   ./tools/sync-skill.sh update <name>             # 更新单个 skill（先备份再覆盖）
#   ./tools/sync-skill.sh update --all              # 更新全部
#   ./tools/sync-skill.sh add <repo> <subdir> <name>  # 新增一个外部 skill 到清单
#                                                     # 例: add foo/bar skills/cool cool-skill
#
# 拉取策略（fetch_snapshot）：
#   ① 优先：若 source(如 anthropic/skills) 已在本项目配成 git remote，
#           用 git archive <remote>/<branch> <subdir> 提取 —— 零认证、最快
#   ② 降级：对任意新仓库用 HTTPS 浅克隆 + sparse-checkout —— 需网络
#
# 依赖：git（用于 archive/clone/diff），python3（用于解析 JSON，系统自带）

set -eo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
SOURCES_FILE="$SCRIPT_DIR/skill-sources.json"
BACKUP_DIR="$PROJECT_ROOT/.skill-backups"

# 全局临时目录登记：脚本退出时统一清理（避免 trap 引用已失效的局部变量）
_CLEANUP_DIRS=()
cleanup() { [ ${#_CLEANUP_DIRS[@]} -gt 0 ] && rm -rf "${_CLEANUP_DIRS[@]}" 2>/dev/null || true; }
trap cleanup EXIT

cd "$PROJECT_ROOT"

die() { echo "❌ $*" >&2; exit 1; }

# 用 python 解析 JSON（macOS/Linux 自带 python3）
# 从 stdin 读取 skill 列表，避免 f-string 转义和引号嵌套问题
json_get() {
  local filter="$1"; shift
  python3 -c "
import json, sys
with open('$SOURCES_FILE') as f:
    data = json.load(f)
skills = data.get('skills', [])
$filter
"
}

# 在已配置的 git remote 中查找指向 owner/repo 的 remote 名（返回 remote 名或空）
# 匹配规则：remote URL 的 path 段 == owner/repo(.git)，支持 ssh 和 https 两种写法
# 实现：先把 remotes 读进 bash 数组（避免管道/进程替换在 $(...) 嵌套里的兼容问题）
find_remote_for_source() {
  local source="$1"  # 形如 anthropics/skills
  local target="${source%.git}"
  local -a remotes=()
  while IFS= read -r line; do
    remotes+=("$line")
  done < <(git remote -v 2>/dev/null | awk '{print $1, $2}' | sort -u)

  local entry rname rurl rp
  for entry in "${remotes[@]}"; do
    read -r rname rurl <<<"$entry"
    [ -z "$rname" ] && continue
    rp="$rurl"
    rp="${rp%.git}"
    if [[ "$rp" == *"://"* ]]; then
      rp="${rp#*://*/}"
    elif [[ "$rp" == *"@"* ]]; then
      rp="${rp#*:}"
    fi
    if [ "$rp" = "$target" ]; then
      echo "$rname"
      return 0
    fi
  done
  return 1
}

# 拉取一个 skill 的上游快照到指定临时目录
# 策略：① 已配置 remote → git archive（最快，零网络认证）
#       ② 任意新仓库   → HTTPS 浅克隆 + sparse-checkout
# 参数：$1=source(owner/repo)  $2=subdir  $3=branch  $4=dest_dir
# 返回：成功 return 0；失败 return 1（不直接 exit，由调用方决定是否致命）
fetch_snapshot() {
  local source="$1" subdir="$2" branch="$3" dest="$4"

  # 关键：函数内部禁用 errexit，手动判定每个策略成败。
  # 否则 set -e 下任何子命令非零都会直接退出整个脚本，无法走到降级策略。
  set +e
  rm -rf "$dest"
  mkdir -p "$dest"

  # 策略 ①：尝试用已配置的 remote（git archive 提取子目录）
  local rname=""
  rname="$(find_remote_for_source "$source")"
  if [ -n "$rname" ]; then
    git fetch "$rname" "$branch" >/dev/null 2>&1
    local strips
    strips="$(awk -F/ '{print NF}' <<<"$subdir")"
    git archive "${rname}/${branch}" "$subdir" 2>/dev/null | tar -x --strip-components="$strips" -C "$dest" 2>/dev/null
    if [ -n "$(ls -A "$dest" 2>/dev/null)" ]; then
      set -e; return 0
    fi
  fi

  # 策略 ②：HTTPS 浅克隆（适用于任意新仓库）
  local tmp_repo
  tmp_repo="$(mktemp -d)"
  git clone --depth 1 --branch "$branch" --sparse "https://github.com/${source}.git" "$tmp_repo" >/dev/null 2>&1
  if [ -d "$tmp_repo/.git" ]; then
    ( cd "$tmp_repo" && git sparse-checkout set "$subdir" >/dev/null 2>&1 )
    if [ -d "$tmp_repo/$subdir" ]; then
      cp -R "$tmp_repo/$subdir/." "$dest/"
      [ -n "$(ls -A "$dest" 2>/dev/null)" ] && { rm -rf "$tmp_repo"; set -e; return 0; }
    fi
  fi
  rm -rf "$tmp_repo"

  set -e
  echo "❌ 拉取失败：${source}#${branch}/${subdir}（检查仓库/分支/子目录；若需认证请先配为 git remote）" >&2
  return 1
}

# ---------- 命令：list ----------
cmd_list() {
  local count
  count="$(json_get 'print(len(skills))')"
  echo "已登记的外部 skill（共 $count 个）："
  echo ""
  printf "%-22s %-28s %-26s %s\n" "NAME" "SOURCE" "SUBDIR" "LOCAL"
  printf "%-22s %-28s %-26s %s\n" "----" "------" "------" "-----"
  json_get '
for s in skills:
    n = s["name"]; src = s["source"]; sub = s["subdir"]; lp = s["local_path"]
    print(n.ljust(22) + " " + src.ljust(28) + " " + sub.ljust(26) + " " + lp)
'
}

# ---------- 命令：status ----------
cmd_status() {
  local tmp
  tmp="$(mktemp -d)"
  _CLEANUP_DIRS+=("$tmp")
  echo "对比本地与上游（拉取快照，不修改本地文件）..."
  echo ""
  while IFS=$'\t' read -r name source subdir branch local_path; do
    if [ ! -d "$local_path" ]; then
      printf "%-22s ⚠️  本地缺失\n" "$name"
      continue
    fi
    fetch_snapshot "$source" "$subdir" "$branch" "$tmp/$name" || {
      printf "%-22s ❌ 上游拉取失败\n" "$name"
      continue
    }
    local diff_out
    diff_out="$(diff -rq "$local_path" "$tmp/$name" 2>/dev/null || true)"
    if [ -z "$diff_out" ]; then
      printf "%-22s ✅ 已是最新\n" "$name"
    else
      local changed
      changed="$(echo "$diff_out" | wc -l | tr -d ' ')"
      printf "%-22s 🔁 有差异（%s 处变更）\n" "$name" "$changed"
    fi
  done < <(json_get '
for s in skills:
    print("\t".join([s["name"], s["source"], s["subdir"], s["branch"], s["local_path"]]))
')
  echo ""
  echo "提示：用 './tools/sync-skill.sh update <name>' 更新某个 skill。"
}

# ---------- 命令：update ----------
# $1 = skill name 或 --all
cmd_update() {
  local target="${1:-}"
  [ -z "$target" ] && die "用法：update <name> 或 update --all"

  local tmp
  tmp="$(mktemp -d)"
  _CLEANUP_DIRS+=("$tmp")

  local ts
  ts="$(date +%Y%m%d-%H%M%S)"

  # 从清单读取一个 skill 的各字段（用 stdin 传 name 避免 bash/python 引号嵌套）
  get_field() {
    local field="$1" name="$2"
    echo "$name" | python3 -c "
import json, sys
name = sys.stdin.read().strip()
with open('$SOURCES_FILE') as f:
    skills = json.load(f)['skills']
print(next(s['$field'] for s in skills if s['name'] == name))
"
  }

  update_one() {
    local name="$1"
    local source subdir branch local_path
    source="$(get_field source "$name")"
    subdir="$(get_field subdir "$name")"
    branch="$(get_field branch "$name")"
    local_path="$(get_field local_path "$name")"

    echo "→ [$name] 从 ${source}#${branch}/${subdir} 更新 → ${local_path}"

    # 1. 拉取上游快照（失败则中止，保留本地未改动）
    fetch_snapshot "$source" "$subdir" "$branch" "$tmp/$name" >/dev/null || \
      die "中止：$name 拉取失败，本地未改动"

    # 2. 备份本地副本（若存在）
    if [ -d "$local_path" ]; then
      mkdir -p "$BACKUP_DIR"
      local bak="$BACKUP_DIR/${name}-${ts}.tar.gz"
      tar czf "$bak" "$local_path" 2>/dev/null || true
      echo "   备份本地副本 → $bak"
      rm -rf "$local_path"
    fi

    # 3. 放入新内容
    mkdir -p "$(dirname "$local_path")"
    cp -R "$tmp/$name" "$local_path"
    echo "   ✅ 更新完成"
  }

  if [ "$target" = "--all" ]; then
    while IFS= read -r name; do
      update_one "$name"
    done < <(json_get 'for s in skills: print(s["name"])')
  else
    # 校验 name 是否在清单里
    get_field source "$target" >/dev/null 2>&1 || \
      die "清单中找不到 skill: $target（用 'list' 命令查看已登记的 skill）"
    update_one "$target"
  fi
  echo ""
  echo "完成。备份目录 $BACKUP_DIR（建议定期清理或加入 .gitignore）。"
}

# ---------- 命令：add ----------
# $1=repo(owner/repo)  $2=subdir  $3=name  [可选 $4=branch $5=local_path]
cmd_add() {
  local repo="$1" subdir="$2" name="$3"
  local branch="${4:-main}"
  local local_path="${5:-skills/$name}"

  [ -z "$repo" ] || [ -z "$subdir" ] || [ -z "$name" ] && \
    die "用法：add <owner/repo> <subdir> <name> [branch] [local_path]"

  # 检查重名
  if echo "$name" | python3 -c "
import json, sys
name = sys.stdin.read().strip()
with open('$SOURCES_FILE') as f:
    skills = json.load(f)['skills']
sys.exit(0 if any(s['name'] == name for s in skills) else 1)
"; then
    die "清单中已存在同名 skill: $name"
  fi

  echo "→ 首次拉取 ${repo}#${branch}/${subdir} ..."
  local tmp
  tmp="$(mktemp -d)"
  _CLEANUP_DIRS+=("$tmp")
  fetch_snapshot "$repo" "$subdir" "$branch" "$tmp/$name" >/dev/null || \
    die "中止：$repo 拉取失败，未添加任何内容"

  # 放入项目
  mkdir -p "$(dirname "$local_path")"
  [ -d "$local_path" ] && die "本地路径已存在: $local_path（请先处理）"
  cp -R "$tmp/$name" "$local_path"

  # 追加到清单（参数通过 argv 传入，避免引号嵌套）
  python3 -c "
import json, sys
name, repo, subdir, branch, local_path = sys.argv[1:6]
with open('$SOURCES_FILE') as f:
    data = json.load(f)
data['skills'].append({
    'name': name,
    'source': repo,
    'subdir': subdir,
    'branch': branch,
    'local_path': local_path,
    'origin': 'external',
    'note': '从 ' + repo + ' 导入'
})
with open('$SOURCES_FILE', 'w') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)
    f.write('\n')
" "$name" "$repo" "$subdir" "$branch" "$local_path"
  echo "✅ 已新增 skill '$name' 到清单，文件位于 $local_path"
}

# ---------- 入口 ----------
main() {
  [ -f "$SOURCES_FILE" ] || die "找不到清单文件: $SOURCES_FILE"
  local cmd="${1:-}"
  shift || true
  case "$cmd" in
    list)   cmd_list "$@" ;;
    status) cmd_status "$@" ;;
    update) cmd_update "$@" ;;
    add)    cmd_add "$@" ;;
    "")     echo "用法: $0 {list|status|update|add}"; echo "  详见脚本头部注释。"; exit 0 ;;
    *)      die "未知命令: $cmd（可用: list, status, update, add）" ;;
  esac
}

main "$@"
