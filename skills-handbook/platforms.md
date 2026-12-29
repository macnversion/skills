# 平台机制对照表（Platforms）

> 记录六个 AI 平台加载 skills 的真实机制：装在哪、什么作用域、怎么装/更新（DSH 为主入口）。  
> **实时安装情况**请看 [`snapshots/`](snapshots/)（脚本自动生成），本文件讲的是**机制**，不频繁变动。

---

## 总览矩阵

| 平台 | 安装目录 | 作用域 | 加载机制 | 安装方式 |
|------|---------|--------|---------|---------|
| **DeepSeek Harness (DSH)** | 项目级 `.dsh/skills/`、`.agents/skills/`；用户级 `~/.dsh/skills/`、`~/.agents/skills/` | 全局 + 项目 | 文件夹扫描（`<name>/SKILL.md` 或 `<name>.md`，仅一级） | 手动复制 / 软链接 |
| **Claude Code** | `.claude-plugin/marketplace.json`（白名单）+ `~/.claude/skills/` | 全局 | 插件白名单 | `/plugin marketplace add` → `/plugin install` |
| **OpenCode** | `~/.config/opencode/skills/` | 仅全局 | 文件夹扫描 | 手动复制 / 软链接 |
| **Codex** | `~/.codex/skills/` | 仅全局 | 文件夹扫描 | 手动复制 / 软链接 |
| **ZCode** | `~/.zcode/skills/` + `~/.zcode/cli/plugins/cache/` | 全局 | 用户目录扫描 + 插件市场 | 手动 + 插件市场自动 |
| **Antigravity** | `~/.gemini/antigravity/skills/`（全局）或 `<项目>/.agent/skills/`（工作区） | 全局 + 工作区 | 文件夹扫描 | 手动复制 / 软链接 |

---

## DeepSeek Harness (DSH)

### 机制
DSH 的本地 skill provider 直接扫描本地目录，识别一级的 `<name>/SKILL.md` 或扁平 `<name>.md`（不递归），并按优先级合并：项目级高于用户级，同名时高优先级覆盖低优先级。

### 关键路径
| 优先级 | 来源 | 路径 |
|---|---|---|
| 100 | 项目级 | `<项目根>/.dsh/skills/` |
| 200 | 项目级（共享） | `<项目根>/.agents/skills/` |
| 400 | 用户级 | `~/.dsh/skills/` |
| 500 | 用户级（共享） | `~/.agents/skills/` |

项目根 = 最近的 `.git` 祖先目录。

### SKILL.md 要求
- frontmatter 必填 `name`（kebab-case）与 `description`；
- 可选 `whenToUse`、`metadata`、`disable-model-invocation`、`user-invocable`；
- 目录内 `scripts/`、`references/` 等资源通过 skill 的 base directory 引用。

### 安装 / 更新
```bash
# 项目级（在本仓库内工作时生效）
mkdir -p .dsh/skills
ln -s ../../skills/pdf .dsh/skills/pdf

# 用户级（全局生效）
mkdir -p ~/.dsh/skills
ln -s "$PWD/skills/pdf" ~/.dsh/skills/pdf
```

> DSH 内置/插件提供的 skills（`office`、`univer`、`bcdp-browser`、`computer-use`、`feishu`、`dsh-doc` 等）来自各插件包，不在上述目录中。

---

## Claude Code

### 机制
Claude Code **不扫描** `skills/` 目录，而是通过一个 **marketplace 白名单** 文件加载插件。即使你在 `skills/` 下放了新文件夹，不写进白名单就不可见——这是刻意设计，防止未完成的草稿被加载。

### 关键路径
- **白名单文件**：本仓库 `.claude-plugin/marketplace.json`
- **本地用户目录**：`~/.claude/skills/`（可手动放独立 skill）

### 安装 / 更新
```bash
# 1. 注册 marketplace（指向本仓库）
/plugin marketplace add /path/to/this/repo

# 2. 安装白名单中的 skill
/plugin install docx
/plugin list           # 查看已安装
```

### 新增 skill 时必须做
编辑 `.claude-plugin/marketplace.json`，在 `plugins` 数组里加一项：
```json
{
  "name": "my-skill",
  "description": "功能描述",
  "source": "./skills/my-skill"
}
```

---

## OpenCode

### 机制
直接扫描固定目录下的所有子文件夹（含符号链接），每个子文件夹就是一个 skill。

### 关键路径
- **唯一目录**：`~/.config/opencode/skills/`
- **仅支持全局作用域**，不支持工作区。

### 安装 / 更新
手动复制或软链接（覆盖前先删除旧目录，确保一致）：
```bash
rm -rf ~/.config/opencode/skills/docx
cp -R skills/docx ~/.config/opencode/skills/docx

# 或软链接（便于跟随源更新）
ln -s "$PWD/skills/docx" ~/.config/opencode/skills/docx
```

---

## Codex

### 机制
与 OpenCode 类似，扫描固定目录下的子文件夹。

### 关键路径
- **唯一目录**：`~/.codex/skills/`
- **仅全局作用域**。

### 安装 / 更新
手动复制或软链接：
```bash
cp -R skills/my-skill ~/.codex/skills/my-skill
# 或软链接（便于跟随源更新）
ln -s /path/to/my-skill ~/.codex/skills/my-skill
```

---

## ZCode

### 机制
**双来源**：用户自建目录 + 插件市场缓存。两者都会被加载。

### 关键路径
| 来源 | 目录 | 说明 |
|------|------|------|
| 用户自建/手装 | `~/.zcode/skills/` | 手动放，常是软链接 |
| 插件市场 | `~/.zcode/cli/plugins/cache/<plugin>/<version>/skills/` | 市场安装后自动缓存 |
| 市场索引 | `~/.zcode/cli/plugins/marketplaces/<market>/marketplace.json` | 类似 Claude Code 的白名单 |

### 安装 / 更新
- **插件市场**的 skill：通过 ZCode 的插件命令安装/升级，自动写入 cache。
- **自建** skill：手动放或软链接到 `~/.zcode/skills/`。

> ZCode 与 Claude Code 同样采用 marketplace 模型，但**多了版本化缓存**目录（`<plugin>/<version>/`）。

---

## Antigravity

### 机制
扫描固定目录，**支持全局和工作区两种作用域**。

### 关键路径
| 作用域 | 目录 |
|--------|------|
| Global | `~/.gemini/antigravity/skills/`（所有项目可用） |
| Workspace | `<项目根>/.agent/skills/`（仅当前项目） |

### 安装 / 更新
手动复制或软链接到对应作用域目录：
```bash
# 全局
cp -R skills/docx ~/.gemini/antigravity/skills/docx

# 工作区（在项目根目录执行）
mkdir -p .agent/skills
cp -R /path/to/this/repo/skills/docx .agent/skills/docx
```

---

## 跨平台同步建议

由于不同平台机制差异大，维护「同一 skill 多端可用」时：

1. **本仓库 `skills/` 是唯一事实源（single source of truth）**——所有修改在这里做。
2. **DSH** 通过项目级 `.dsh/skills/` 或用户级 `~/.dsh/skills/` 的软链接同步（本仓库仅做筛选，不自动安装）。
3. **Claude Code** 靠 marketplace 白名单，**OpenCode / Codex / ZCode / Antigravity** 靠手动复制/软链接。
4. 跑 `bash skills-handbook/scripts/snapshot.sh` 刷新快照，确认各端真的装上了。

---

## 维护说明
- 路径变更或新增平台时，更新本文件 + `snapshot.sh` 里的目录变量。
- `snapshot.sh` 支持环境变量覆盖路径，例如 `CODEX_DIR=/custom/path bash snapshot.sh`。
