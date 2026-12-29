# Agent Skills (Macnversion Fork)

本项目是 Anthropic Agent Skills 的 Fork 版本，现以 **DeepSeek Harness (DSH)** 为主要入口进行策展。经过 2026-12-29 清理，只保留对 DSH 仍有增量价值的 3 个 Skill：

`pdf` · `frontend-design` · `mcp-builder`

清理原则：

- **与 DSH 原生能力重叠的移除**：`docx` / `pptx` / `xlsx`（DSH 的 `office-*` 明确走 Univer，禁止 python-docx / openpyxl / XML 写入）；`skill-creator`（DSH 用 `dsh-doc` 创建 Skill，且其评测脚本依赖 `claude -p`）。
- **Claude 专用移除**：`claude-api`。
- **保留的 3 个**：PDF 处理（DSH 无原生 PDF skill）、前端设计指导（模型无关）、MCP server 构建（模型无关）。

| 部分 | 目录 | 作用 |
|------|------|------|
| **① Skill 源码** | [`skills/`](skills/) | 当前保留的 3 个 Skill 本体（SKILL.md + scripts + resources） |
| **② Skills 知识库** | [`skills-handbook/`](skills-handbook/README.md) | 登记各平台已装 Skills、平台机制对照、安装快照与速查表 |
| **③ 同步工具** | [`tools/`](tools/) | `sync-skill.sh` + `skill-sources.json`，按来源更新上游 Skill |

> 装了/卸了 skill？跑 `bash skills-handbook/scripts/snapshot.sh` 刷新各平台安装快照。

## 1. 在 DeepSeek Harness (DSH) 中使用

DSH 的本地 skill provider 直接扫描以下目录，识别一级的 `<name>/SKILL.md` 或扁平 `<name>.md`（不递归）：

| 优先级 | 来源 | 路径 |
|---|---|---|
| 100 | 项目级 | `<项目根>/.dsh/skills/` |
| 200 | 项目级（共享） | `<项目根>/.agents/skills/` |
| 400 | 用户级 | `~/.dsh/skills/` |
| 500 | 用户级（共享） | `~/.agents/skills/` |

项目根 = 最近的 `.git` 祖先目录。frontmatter 必填 `name`（kebab-case）与 `description`，可选 `whenToUse`、`metadata`、`disable-model-invocation`、`user-invocable`。

本仓库已通过软链接接入 DSH：

- **项目级**：`.dsh/skills/<name>` → `../../skills/<name>`（在本仓库内工作时生效）
- **用户级**：`~/.dsh/skills/<name>` → 本仓库 `skills/<name>`（全局生效）

手动安装示例：

```bash
mkdir -p ~/.dsh/skills
ln -s "$PWD/skills/pdf" ~/.dsh/skills/pdf
ln -s "$PWD/skills/frontend-design" ~/.dsh/skills/frontend-design
ln -s "$PWD/skills/mcp-builder" ~/.dsh/skills/mcp-builder
```

> DSH 内置/插件提供的 skills（`office`、`univer`、`bcdp-browser`、`computer-use`、`feishu`、`dsh-doc` 等）由各插件包提供，不占用本仓库。

## 2. 目录结构规范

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

## 3. 其它平台

### Claude Code (Marketplace 模式)

Claude Code 通过 `.claude-plugin/marketplace.json` **白名单**加载插件：在 `skills/` 下添加新文件夹不会自动可见，必须显式登记。

```bash
# 1. 注册 Marketplace
/plugin marketplace add /path/to/this/repo

# 2. 安装 Skill
/plugin install pdf
/plugin install frontend-design

# 查看已安装
/plugin list
```

### OpenCode / Codex / ZCode / Antigravity

各平台的安装目录、作用域与手动复制/软链接方式见 [skills-handbook/platforms.md](skills-handbook/platforms.md)。

---

## 4. 开发须知

新增一个 Skill：

1. 在 `skills/` 下创建新文件夹（如 `my-new-tool`）。
2. 在该文件夹内创建 `SKILL.md`，按规范编写 frontmatter 与指令。
3. 在 `.dsh/skills/` 下创建软链接：`ln -s ../../skills/my-new-tool .dsh/skills/my-new-tool`。
4. 如需兼容 Claude Code，编辑 `.claude-plugin/marketplace.json`，在 `plugins` 数组中添加一项：
   ```json
   {
     "name": "my-new-tool",
     "description": "Your description here",
     "source": "./skills/my-new-tool"
   }
   ```
5. 运行 `bash skills-handbook/scripts/snapshot.sh` 刷新平台快照。

---

## 5. 同步上游 Skill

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

## 6. 常见问题

**Q: 我在 skills 目录下加了文件，为什么 DSH 看不到？**
A: DSH 只扫描项目级 `.dsh/skills`、`.agents/skills` 与用户级 `~/.dsh/skills`、`~/.agents/skills` 下的一级目录。确认已创建软链接或复制到这些目录，且 `SKILL.md` 的 frontmatter 包含 `name` 和 `description`。

**Q: 我在 skills 目录下加了文件，为什么 Claude Code 看不到？**
A: 请检查 `.claude-plugin/marketplace.json`。Claude Code 只加载该文件中列出的插件。

**Q: 上游更新后，已删除的 Skill 会不会又回来？**
A: 如果直接 `git merge upstream/main`，上游重新引入的文件会回来。更推荐用 `tools/sync-skill.sh` 只更新当前保留的 Skill；若做整仓合并，合并后需重新检查 `skills/` 与白名单。

**Q: 同步工具会覆盖我的修改吗？**
A: 会。`sync-skill.sh` 更新时会先备份本地副本到 `.skill-backups/` 再覆盖；请在本仓库 `skills/` 内做修改并注意合并。
