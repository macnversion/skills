# Agent Skills (Macnversion Fork)

本项目是 Anthropic Agent Skills 的 Fork 版本。经过 2026-12-29 的清理，只保留上游仍在活跃维护、对当前 Agent 工作流仍有价值的 8 个 Skill：

`claude-api` · `docx` · `pdf` · `pptx` · `xlsx` · `frontend-design` · `mcp-builder` · `skill-creator`

本项目包含三部分：

| 部分 | 目录 | 作用 |
|------|------|------|
| **① Skill 源码** | [`skills/`](skills/) | 当前保留的 8 个 Skill 本体（SKILL.md + scripts + resources） |
| **② Skills 知识库** | [`skills-handbook/`](skills-handbook/README.md) | 登记各平台已装 Skills、平台机制对照、安装快照与速查表 |
| **③ 同步工具** | [`tools/`](tools/) | `sync-skill.sh` + `skill-sources.json`，按来源更新上游 Skill |

> 装了/卸了 skill？跑 `bash skills-handbook/scripts/snapshot.sh` 刷新各平台安装快照。

## 1. 目录结构规范

每个 Skill 都是一个独立文件夹，并包含核心描述文件 `SKILL.md`。

### 标准结构示例
```text
skills/
└── my-skill-name/          <-- Skill 文件夹 (名称必须为小写, 用连字符分隔)
    ├── SKILL.md            <-- [必须] 核心定义文件 (包含 YAML 头信息和 Markdown 指令)
    ├── scripts/            <-- [可选] 辅助脚本 (Python, Node.js 等)
    └── resources/          <-- [可选] 静态资源文件 (模板, 图片等)
```

### SKILL.md 格式要求
`SKILL.md` 文件必须以 YAML frontmatter 开头：
```markdown
---
name: my-skill-name        # 必须与文件夹名称一致
description: 简短描述这个 Skill 的功能和适用场景
---

# My Skill Name

[详细的 Prompt 指令内容...]
```

---

## 2. 安装与使用

### Claude Code (Marketplace 模式)

Claude Code 通过 `.claude-plugin/marketplace.json` **白名单**加载插件：在 `skills/` 下添加新文件夹不会自动可见，必须显式登记。

```bash
# 1. 注册 Marketplace
/plugin marketplace add /path/to/this/repo

# 2. 安装 Skill
/plugin install docx
/plugin install pdf

# 查看已安装
/plugin list
```

### 其它平台 (OpenCode / Codex / ZCode / Antigravity)

各平台的安装目录、作用域与手动复制/软链接方式见 [skills-handbook/platforms.md](skills-handbook/platforms.md)。

---

## 3. 开发须知

新增一个 Skill：

1. 在 `skills/` 下创建新文件夹（如 `my-new-tool`）。
2. 在该文件夹内创建 `SKILL.md`，按规范编写 frontmatter 与指令。
3. 编辑 `.claude-plugin/marketplace.json`，在 `plugins` 数组中添加一项：
   ```json
   {
     "name": "my-new-tool",
     "description": "Your description here",
     "source": "./skills/my-new-tool"
   }
   ```
4. 运行 `bash skills-handbook/scripts/snapshot.sh` 刷新平台快照。

---

## 4. 同步上游 Skill

所有 Skill 的来源记录在 `tools/skill-sources.json`，统一由 `tools/sync-skill.sh` 管理：

```bash
./tools/sync-skill.sh list                 # 列出已登记的外部 skill
./tools/sync-skill.sh status               # 检查本地 vs 上游差异
./tools/sync-skill.sh update <name>        # 更新单个（先备份再覆盖）
./tools/sync-skill.sh update --all         # 更新全部
./tools/sync-skill.sh add <repo> <subdir> <name>  # 登记新来源
```

> 更新前会自动备份本地副本到 `.skill-backups/`。

也可以直接同步整个上游仓库：

```bash
git fetch upstream
git merge upstream/main
```

---

## 5. 常见问题

**Q: 我在 skills 目录下加了文件，为什么 Claude Code 看不到？**
A: 请检查 `.claude-plugin/marketplace.json`。Claude Code 只加载该文件中列出的插件。

**Q: 上游更新后，已删除的 Skill 会不会又回来？**
A: 如果直接 `git merge upstream/main`，上游重新引入的文件会回来。更推荐用 `tools/sync-skill.sh` 只更新当前保留的 Skill；若做整仓合并，合并后需重新检查 `skills/` 与白名单。

**Q: 同步工具会覆盖我的修改吗？**
A: 会。`sync-skill.sh` 更新时会先备份本地副本到 `.skill-backups/` 再覆盖；请在本仓库 `skills/` 内做修改并注意合并。
