# Skills 总清单（Inventory）

> 一张表看懂：**每个 skill 装在哪些平台**。  
> 实时数据以 [`snapshots/`](snapshots/) 为准（脚本生成）；本表是**人维护的总览**，可加备注。  
> 最后核对：2026-12-29（以 DSH 为主入口清理后，基于真实扫描）

> **维护约定**：安装/卸载某 skill 后，跑一次 `bash skills-handbook/scripts/snapshot.sh` 刷新快照，然后回来更新本表的勾。

---

## 一、本仓库保留的 skills（skills/ 目录内）

> 2026-12-29 清理记录：
> - 第一轮移除 11 个过时/低价值的上游示例（algorithmic-art、brand-guidelines、canvas-design、doc-coauthoring、internal-comms、slack-gif-creator、theme-factory、web-artifacts-builder、webapp-testing、academy-guide、discernment-nudge）。
> - 第二轮按 DSH 视角移除 5 个：`docx` / `pptx` / `xlsx`（与 DSH `office-*` / Univer 重叠且冲突）、`skill-creator`（DSH 用 `dsh-doc`，评测脚本依赖 `claude -p`）、`claude-api`（Claude 专用）。

当前保留 3 个，已接入 **DSH**（项目级 `.dsh/skills/` + 用户级 `~/.dsh/skills/` 软链接）和 **Claude Code** 白名单：

| Skill | 类别 | DSH | Claude Code | OpenCode | Codex | ZCode | 备注 |
|-------|------|:---:|:---:|:---:|:---:|:---:|------|
| `pdf` | 文档 | ✅ | ✅ | – | – | – | PDF 处理（DSH 无原生 PDF skill） |
| `frontend-design` | 前端 | ✅ | ✅ | – | – | – | 前端 UI 设计指导 |
| `mcp-builder` | 工具 | ✅ | ✅ | – | – | – | MCP server 构建 |

---

## 二、DSH 原生 / 插件 skills（不占本仓库）

> 以下由 DSH 内置包或已装插件提供，不在本仓库 `skills/` 内。

- **文档 / Office**：`office`、`office-docx`、`office-pptx`、`office-xlsx`，以及 `univer`、`univer-doc`、`univer-sheet`、`univer-slide`、`univer-base`、`univer-board`、`univer-cross-unit-formula`、`univer-embed`（走 Univer 结构化工具）
- **浏览器 / 桌面**：`bcdp-browser`、`computer-use`
- **DSH 自身**：`dsh-doc`、`official-plugins`、`personalized-pages`、`dsh-market-install-card`、`dsh-upgrade-plugin`
- **连接器**：`feishu`、`agently-mail`
- **用户插件**：`dsh-guizang-design`（含 `guizang-page-skill`、`guizang-ppt-skill`、`guizang-social-card-skill`、`humanizer-zh`，按 preset 生效）

---

## 三、第三方 / 独立 skills（非本仓库）

> 2026-12-29 实际扫描结果，完整路径见 `snapshots/`。

| Skill | 来源 | DSH | Claude Code | OpenCode | Codex | ZCode | 备注 |
|-------|------|:---:|:---:|:---:|:---:|:---:|------|
| `agently-mail` | 第三方 | ✅ | ✅ | – | – | ✅ | 软链接到 `~/.agents/skills/agently-mail` |
| `kimi-webbridge` | 第三方 | – | ✅ | – | ✅ | ✅ | 三端本地目录均有 |
| `ui-ux-pro-max` | 第三方 | – | ✅ | – | – | – | Claude Code 本地目录 |
| `hatch-pet` | 第三方 | – | – | – | ✅ | – | Codex 本地目录 |
| `yao-meta-skill` | 自研（外部仓库） | – | – | – | ✅ | – | 软链接到 `~/CodeSpace/github_fork_project/yao-meta-skill` |
| `quarkclouddrive` | 第三方 | – | – | – | – | ✅ | ZCode 本地目录 |

### ZCode 插件市场 skills

插件缓存中按版本存放的 skills（以 `snapshots/zcode.md` 为准），包括：`android-dev`、`ios-dev`、`restore-legacy-sessions`、`browser-use`、`computer-use`、`design`（含 `frontend-design`、`brand-guidelines` 等）、`documents`、`pdf`、`presentations`、`spreadsheets`、`skill-creator`、`visualize`、`video-*` 等。缓存存在多版本，实际启用状态以 ZCode 为准。

---

## 四、待办 / 待登记

> 装了新 skill 但还没来得及建速查表 / 备注的，先记在这里，避免遗忘。

（2026-12-29 清理：cheatsheets 仅保留模板 `_template.md`，历史速查表已移除。）

---

## 维护小抄

```bash
# 1. 装了/卸载了 skill 后，刷新快照
bash skills-handbook/scripts/snapshot.sh

# 2. 打开本文件，对照 snapshots/ 的最新结果更新上面的勾和备注
# 3. 如果是重要 skill，去 cheatsheets/ 建一张速查表
```
