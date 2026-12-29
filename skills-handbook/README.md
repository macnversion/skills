# Skills Handbook —— 已安装 Skills 知识库

> 这个文件夹解决一个问题：**我在 DeepSeek Harness (DSH) / Claude Code / OpenCode / Codex / ZCode / Antigravity 上到底装了哪些 skill，各自怎么用？**  
> 它和仓库根的 `skills/` 互补：
> - `skills/` = skill 的**源码与开发**（SKILL.md + scripts + resources）
> - `skills-handbook/` = skill 的**登记与速查**（装在哪 + 怎么用）

---

## 文件导航

| 我想…… | 看哪里 |
|--------|--------|
| 一眼看到所有 skill 装在哪些平台 | 📋 [`inventory.md`](inventory.md) |
| 知道某平台怎么装/更新 skill、装在哪 | ⚙️ [`platforms.md`](platforms.md) |
| 看某平台**此刻**实际装了什么 | 📸 [`snapshots/`](snapshots/)（脚本自动生成） |
| 快速回忆某个重要 skill 怎么用 | 📑 [`cheatsheets/`](cheatsheets/) |

### 目录结构
```
skills-handbook/
├── README.md          ← 你在这里
├── platforms.md       # 六平台机制对照表（DSH 优先；装在哪、怎么装）
├── inventory.md       # 总清单矩阵（人维护：每个 skill 装在哪）
├── snapshots/         # 脚本自动生成：各平台当前安装快照（真实事实）
├── cheatsheets/       # 重要 skill 的速查表（人维护：怎么用）
│   └── _template.md   # 速查表统一模板
└── scripts/
    └── snapshot.sh    # 扫描六平台 → 生成 snapshots/*.md
```

---

## 怎么用

### 场景 1：忘了某 skill 装没装、装在哪
1. 打开 [`inventory.md`](inventory.md)，按表查勾。
2. 想要实时确认，看对应 `snapshots/<平台>.md`。

### 场景 2：忘了某 skill 怎么用
1. 去 [`cheatsheets/`](cheatsheets/) 找同名 .md。
2. 没有？说明还没建速查表——用 `_template.md` 建一张（见下）。

### 场景 3：刚装了/卸了某个 skill
```bash
bash skills-handbook/scripts/snapshot.sh
```
然后到 `inventory.md` 更新对应的勾 / 备注。

---

## 怎么维护

### 刷新快照（机器干）
```bash
# 扫描六平台，覆盖写入 snapshots/（不动 inventory 和 cheatsheets）
bash skills-handbook/scripts/snapshot.sh

# 只想在终端看一眼，不写文件
bash skills-handbook/scripts/snapshot.sh list
```
- 快照脚本只动 `snapshots/`，安全。
- 支持环境变量覆盖路径，例如 `CODEX_DIR=/custom/path bash snapshot.sh`。

### 维护总清单（人干）
- 安装/卸载 skill 后：跑快照脚本 → 对照 `inventory.md` 更新勾和备注。

### 建速查表（人干）
- 对**重要、常用、或容易忘**的 skill，复制 [`cheatsheets/_template.md`](cheatsheets/_template.md)，改名 `<skill-name>.md`，按模板填。
- 不必每个 skill 都建——只建值得"30 秒回忆"的。

---

## 当前覆盖的平台

| 平台 | 状态 |
|------|------|
| DeepSeek Harness (DSH) | ✅ 仅快照扫描：项目级 `.dsh/skills`、`.agents/skills`；用户级 `~/.dsh/skills`、`~/.agents/skills` |
| Claude Code | ✅ 通过 marketplace.json 白名单扫描 |
| OpenCode | ✅ `~/.config/opencode/skills/` |
| Codex | ✅ `~/.codex/skills/` |
| ZCode | ✅ 用户目录 + 插件市场缓存 |
| Antigravity | ✅ `~/.gemini/antigravity/skills/` |

新增平台时：更新 [`platforms.md`](platforms.md) + 在 `scripts/snapshot.sh` 里加一个 `gen_<platform>` 函数。
