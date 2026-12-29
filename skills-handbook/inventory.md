# Skills 总清单（Inventory）

> 一张表看懂：**每个 skill 装在哪些平台**。  
> 实时数据以 [`snapshots/`](snapshots/) 为准（脚本生成）；本表是**人维护的总览**，可加备注。  
> 最后核对：2026-12-29（清理后，基于真实扫描）

> **维护约定**：安装/卸载某 skill 后，跑一次 `bash skills-handbook/scripts/snapshot.sh` 刷新快照，然后回来更新本表的勾。

---

## 一、本仓库自带 skills（skills/ 目录内）

> 2026-12-29 清理：移除 11 个过时/低价值的上游示例
> （`algorithmic-art`、`brand-guidelines`、`canvas-design`、`doc-coauthoring`、`internal-comms`、`slack-gif-creator`、`theme-factory`、`web-artifacts-builder`、`webapp-testing`、`academy-guide`、`discernment-nudge`）。
> 需要时可从 git 历史（提交 `fbb2faf` 或备份分支 `backup/pre-cleanup-2026-12-29`）恢复。

这 8 个是当前保留的，**已全部注册到 Claude Code 白名单**。其它平台按需安装。

| Skill | 类别 | Claude Code | OpenCode | Codex | ZCode | 备注 |
|-------|------|:---:|:---:|:---:|:---:|------|
| `docx` | 文档 | ✅ | – | – | – | Word 文档 |
| `pdf` | 文档 | ✅ | – | – | – | PDF 处理 |
| `pptx` | 文档 | ✅ | – | – | – | PPT 演示文稿 |
| `xlsx` | 文档 | ✅ | – | – | – | Excel 表格 |
| `frontend-design` | 前端 | ✅ | – | – | – | 前端 UI 设计 |
| `mcp-builder` | 工具 | ✅ | – | – | – | MCP server 构建 |
| `skill-creator` | 工具 | ✅ | – | – | – | skill 创建与评估 |
| `claude-api` | 开发 | ✅ | – | – | – | Claude API 参考 |

---

## 二、第三方 / 独立 skills（非本仓库）

> 2026-12-29 实际扫描结果，完整路径见 `snapshots/`。

| Skill | 来源 | Claude Code | OpenCode | Codex | ZCode | 备注 |
|-------|------|:---:|:---:|:---:|:---:|------|
| `agently-mail` | 第三方 | ✅ | – | – | ✅ | 软链接到 `~/.agents/skills/agently-mail` |
| `kimi-webbridge` | 第三方 | ✅ | – | ✅ | ✅ | 三端本地目录均有 |
| `ui-ux-pro-max` | 第三方 | ✅ | – | – | – | Claude Code 本地目录 |
| `hatch-pet` | 第三方 | – | – | ✅ | – | Codex 本地目录 |
| `yao-meta-skill` | 自研（外部仓库） | – | – | ✅ | – | 软链接到 `~/CodeSpace/github_fork_project/yao-meta-skill` |
| `quarkclouddrive` | 第三方 | – | – | – | ✅ | ZCode 本地目录 |

### ZCode 插件市场 skills

插件缓存中按版本存放的 skills（以 `snapshots/zcode.md` 为准），包括：`android-dev`、`ios-dev`、`restore-legacy-sessions`、`browser-use`、`computer-use`、`design`（含 `frontend-design`、`brand-guidelines` 等）、`documents`、`pdf`、`presentations`、`spreadsheets`、`skill-creator`、`visualize`、`video-*` 等。缓存存在多版本，实际启用状态以 ZCode 为准。

---

## 三、待办 / 待登记

> 装了新 skill 但还没来得及建速查表 / 备注的，先记在这里，避免遗忘。

- [x] 给 `superpowers` 系列建一张总速查表 → [`cheatsheets/superpowers.md`](cheatsheets/superpowers.md)
- [x] 给 `yao-meta-skill` 建速查表 → [`cheatsheets/yao-meta-skill.md`](cheatsheets/yao-meta-skill.md)

---

## 维护小抄

```bash
# 1. 装了/卸载了 skill 后，刷新快照
bash skills-handbook/scripts/snapshot.sh

# 2. 打开本文件，对照 snapshots/ 的最新结果更新上面的勾和备注
# 3. 如果是重要 skill，去 cheatsheets/ 建一张速查表
```
