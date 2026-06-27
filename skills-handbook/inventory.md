# Skills 总清单（Inventory）

> 一张表看懂：**每个 skill 装在哪些平台**。  
> 实时数据以 [`snapshots/`](snapshots/) 为准（脚本生成）；本表是**人维护的总览**，可加备注。  
> 最后核对：2026-06-27（首次建立，基于真实扫描）

> **维护约定**：安装/卸载某 skill 后，跑一次 `bash skills-handbook/scripts/snapshot.sh` 刷新快照，然后回来更新本表的勾。

---

## 一、本仓库自带 skills（skills/ 目录内）

这 17 个是本仓库开发/维护的，**已全部注册到 Claude Code 白名单**。其它平台按需安装。

| Skill | 类别 | Claude Code | OpenCode | Codex | ZCode | 备注 |
|-------|------|:---:|:---:|:---:|:---:|------|
| `docx` | 文档 | ✅ | ✅ | – | ✅ | Word 文档，跨三端主力 |
| `pdf` | 文档 | ✅ | – | – | ✅ | PDF 处理 |
| `pptx` | 文档 | ✅ | – | – | – | PPT 演示文稿 |
| `xlsx` | 文档 | ✅ | ✅ | – | – | Excel 表格 |
| `doc-coauthoring` | 文档 | ✅ | – | – | – | 文档协作流程 |
| `internal-comms` | 写作 | ✅ | – | – | – | 内部沟通文案 |
| `algorithmic-art` | 创意 | ✅ | – | – | – | p5.js 算法艺术 |
| `brand-guidelines` | 设计 | ✅ | – | – | – | Anthropic 品牌 |
| `canvas-design` | 创意 | ✅ | – | – | – | PNG/PDF 视觉设计 |
| `theme-factory` | 设计 | ✅ | – | – | – | 主题样式工具 |
| `frontend-design` | 前端 | ✅ | – | – | – | 前端 UI 设计 |
| `web-artifacts-builder` | 前端 | ✅ | – | – | – | React HTML 构件 |
| `webapp-testing` | 测试 | ✅ | – | – | – | Playwright Web 测试 |
| `slack-gif-creator` | 创意 | ✅ | – | – | – | Slack GIF |
| `mcp-builder` | 工具 | ✅ | – | – | – | MCP server 构建 |
| `skill-creator` | 工具 | ✅ | – | – | ✅ | skill 创建器 |
| `claude-api` | 开发 | ✅ | – | – | – | Claude API 文档 |

---

## 二、第三方 / 独立 skills（非本仓库）

这些 skill 不在本仓库 `skills/` 内，是各平台独立安装的。维护重点在这里——容易遗忘。

| Skill | 来源 | Claude Code | OpenCode | Codex | ZCode | 安装方式 / 备注 |
|-------|------|:---:|:---:|:---:|:---:|------|
| `yao-meta-skill` | 自研（外部仓库） | – | – | ✅ | ✅ | 软链接到 `~/CodeSpace/github_fork_project/yao-meta-skill` |
| `superpowers` | 第三方 | – | ✅ | – | ✅ | OpenCode 软链接；ZCode 走插件市场 v5.1.0 |

### ZCode superpowers 子 skills（插件市场，随 superpowers v5.1.0 一起装）

> 这些是 superpowers 包内的多个 skill，统一在 `~/.zcode/cli/plugins/cache/zcode-plugins-official/superpowers/5.1.0/skills/`。

`brainstorming` · `dispatching-parallel-agents` · `executing-plans` · `finishing-a-development-branch` · `receiving-code-review` · `requesting-code-review` · `subagent-driven-development` · `systematic-debugging` · `test-driven-development` · `using-git-worktrees` · `using-superpowers` · `verification-before-completion` · `writing-plans` · `writing-skills`

### ZCode 其它插件市场 skills

| Skill | 所属插件 | 备注 |
|-------|---------|------|
| `android-dev` | android-emulator v0.1.0 | Android 开发 |
| `ios-dev` | ios-simulator v0.1.0 | iOS 开发 |
| `restore-legacy-sessions` | restore-legacy-sessions v0.1.0 | 会话恢复 |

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
