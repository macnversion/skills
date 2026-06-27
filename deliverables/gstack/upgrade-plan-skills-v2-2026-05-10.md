# Skills 仓库 v2.0 升级计划 — 全新架构方案

**日期**：2026-05-10
**场景**：产品评审（升级路线规划）
**参与成员**：主理人 Gu（分析 + 规划）
**项目**：macnversion/skills（Fork 自 anthropics/skills）

---

## TL;DR

- **目标**：将现有 17 个工具类 Skill 的仓库，升级为支持 5 个平台、含 8+ 专家 Skill 的综合性 AI Agent Skill 仓库
- **核心变更**：目录重组（分类）+ SKILL.md 规范扩展 + 安装器升级（5 平台）+ 新增 8 个专家 Skill + CI 自动化
- **周期**：6-8 周
- **风险**：中等（保持上游同步能力，渐进式迁移）

---

## 1. 现状分析

### 1.1 项目来源
- Fork 自 `anthropics/skills`（Anthropic 官方 Skill 仓库）
- Git remote：`origin` (macnversion) + `upstream` (anthropics)
- 当前 17 个 Skill，纯工具型，无分类

### 1.2 现有 Skill 清单

| 分类 | Skill | 行数 | 有脚本 |
|------|-------|------|--------|
| 文档处理 | docx (590), pdf (314), pptx (232), xlsx (291) | 4 个 | scripts/ |
| 创意设计 | algorithmic-art (404), canvas-design (129), frontend-design (42), slack-gif-creator (254), web-artifacts-builder (73) | 5 个 | 部分 |
| 开发工具 | claude-api (243), mcp-builder (236), skill-creator (485), webapp-testing (95) | 4 个 | scripts/ |
| 写作协作 | doc-coauthoring (375), internal-comms (32) | 2 个 | 无 |
| 主题样式 | theme-factory (59), brand-guidelines (73) | 2 个 | 无 |

### 1.3 平台调研结果

| 平台 | Skill 路径 | 格式兼容性 | 特殊要求 |
|------|-----------|-----------|---------|
| **Claude Code** | `~/.claude/skills/` + marketplace.json 白名单 | SKILL.md 标准格式 | 需要 `.claude-plugin/marketplace.json` |
| **Codex CLI** | `$CWD/.agents/skills/` (项目级) / `~/.agents/skills/` (用户级) / `/etc/codex/skills/` (系统级) | SKILL.md 标准格式 + 可选 `agents/openai.yaml` | 支持 `AGENTS.md` 指令层 |
| **WorkBuddy** | `~/.workbuddy/skills/` | SKILL.md 扩展格式（兼容 Claude 格式） | 支持 `description_zh/en`、`meta.json`、`_skillhub_meta.json` |
| **Open Code** | `~/.config/opencode/skills/` | SKILL.md 标准格式 | 仅全局作用域 |
| **Antigravity** | `~/.gemini/antigravity/skills/` (全局) / `<project>/.agent/skills/` (项目级) | SKILL.md 标准格式 | 全局 + 工作区双作用域 |

### 1.4 Agent Skills 规范（agentskills.io）
- 开放标准，40+ AI 工具支持
- 核心格式：`SKILL.md`（YAML frontmatter + Markdown 指令）
- 必须字段：`name`（1-64字符，小写连字符）、`description`（1-1024字符）
- 可选字段：`license`、`compatibility`、`metadata`、`allowed-tools`（实验性）
- 三层加载：元数据（启动时）→ 指令（激活时）→ 资源（按需）
- SKILL.md 建议不超过 500 行

---

## 2. 目标架构

### 2.1 目录结构（v2.0）

```
skills/
├── README.md                     # 总览文档
├── spec/                         # 规范文档
│   └── agent-skills-spec.md      # 指向 agentskills.io
├── template/                     # Skill 模板
│   ├── SKILL.md                  # 基础模板
│   ├── expert-template/          # 专家类 Skill 模板
│   └── tool-template/            # 工具类 Skill 模板
├── skills-manager/               # 统一安装器
│   └── manage_skills.py          # 支持 5 个 --target
├── .claude-plugin/               # Claude Code marketplace
│   └── marketplace.json
├── .codex-plugin/                # Codex plugin manifest（新增）
│   └── plugin.json
├── .codebuddy-plugin/            # WorkBuddy plugin manifest（新增）
│   └── plugin.json
│
└── skills/                       # 所有 Skill
    ├── tools/                    # 工具类 Skill
    │   ├── docx/
    │   ├── pdf/
    │   ├── pptx/
    │   └── xlsx/
    ├── experts/                  # 专家类 Skill（新增）
    │   ├── product-reviewer/
    │   ├── security-auditor/
    │   ├── qa-engineer/
    │   ├── design-consultant/
    │   ├── debug-investigator/
    │   ├── tech-writer/
    │   ├── data-analyst/
    │   └── devops-engineer/
    ├── creative/                 # 创意类 Skill
    │   ├── algorithmic-art/
    │   ├── canvas-design/
    │   ├── frontend-design/
    │   ├── slack-gif-creator/
    │   └── web-artifacts-builder/
    ├── dev/                      # 开发工具类 Skill
    │   ├── claude-api/
    │   ├── mcp-builder/
    │   ├── skill-creator/
    │   └── webapp-testing/
    └── writing/                  # 写作协作类 Skill
        ├── doc-coauthoring/
        ├── internal-comms/
        ├── theme-factory/
        └── brand-guidelines/
```

### 2.2 SKILL.md 规范扩展（向后兼容）

所有 Skill 的 SKILL.md 扩展如下字段：

```yaml
---
name: security-auditor
description: CSO 级安全审计（OWASP Top 10 + STRIDE 威胁建模）。当用户请求安全审计、威胁分析、漏洞扫描、渗透测试时触发。
description_zh: "CSO 级安全审计（OWASP Top 10 + STRIDE 威胁建模）"
description_en: "CSO-level security audit with OWASP Top 10 and STRIDE threat modeling"
license: MIT
compatibility: Requires Bash, Read, Write tools. No external dependencies.
metadata:
  author: macnversion
  version: "1.0.0"
  category: expert           # tools | experts | creative | dev | writing
  platforms: "claude-code,codex,workbuddy,opencode,antigravity"
  priority: "P0"             # P0 (核心) | P1 (重要) | P2 (增强)
allowed-tools: Bash Read Write WebSearch WebFetch
---
```

**兼容性说明**：
- `name` + `description`：所有平台通用（agentskills.io 规范）
- `description_zh/en`：WorkBuddy 扩展字段，其他平台忽略
- `metadata.category`：用于仓库内部分类，非规范字段
- `metadata.platforms`：声明支持的平台，安装器可据此过滤
- `allowed-tools`：实验性字段，Claude Code / Codex / WorkBuddy 各有实现

### 2.3 专家 Skill 规划（8 个）

| # | 名称 | 代号 | 功能 | 优先级 | 预估行数 |
|---|------|------|------|--------|---------|
| 1 | `product-reviewer` | 产品评审员 | CEO/产品评审、Office Hours、Autoplan、PR 代码审查 | P0 | 400-500 |
| 2 | `security-auditor` | 安全审计员 | CSO 安全审计（OWASP Top 10 + STRIDE 威胁建模） | P0 | 350-450 |
| 3 | `qa-engineer` | QA 工程师 | QA 测试、Ship 发布、Canary 监控、部署验证 | P0 | 350-400 |
| 4 | `design-consultant` | 设计顾问 | 设计系统审查、视觉评审、设计变体推荐 | P1 | 300-400 |
| 5 | `debug-investigator` | 调查员 | 调试、根因分析、健康检查、回顾复盘 | P1 | 300-350 |
| 6 | `tech-writer` | 技术文档师 | API 文档、README、变更日志、知识库文章 | P2 | 250-300 |
| 7 | `data-analyst` | 数据分析师 | 数据清洗、SQL 优化、可视化、报表生成 | P2 | 300-350 |
| 8 | `devops-engineer` | DevOps 工程师 | CI/CD、Docker、K8s、基础设施即代码 | P2 | 300-350 |

### 2.4 安装器升级（manage_skills.py v2）

新增 `--target` 选项：

| Target | 全局路径 | 项目路径 | 特殊处理 |
|--------|---------|---------|---------|
| `claude-code` | `~/.claude/skills/` | 无 | 需同步更新 marketplace.json |
| `codex` | `~/.agents/skills/` | `<project>/.agents/skills/` | 可选生成 AGENTS.md |
| `workbuddy` | `~/.workbuddy/skills/` | 无 | 生成 `_skillhub_meta.json` |
| `opencode` | `~/.config/opencode/skills/` | 无 | 无 |
| `antigravity` | `~/.gemini/antigravity/skills/` | `<project>/.agent/skills/` | 全局 + 工作区 |

新增功能：
- `--category <tools|experts|creative|dev|writing>`：只安装特定分类
- `--platform <claude-code|codex|workbuddy|opencode|antigravity>`：只安装兼容该平台的 Skill
- `--init`：在项目目录初始化配置文件（如 `.codex-plugin/plugin.json`）
- `--validate`：验证所有 SKILL.md 符合 agentskills.io 规范

---

## 3. 实施计划（6-8 周）

### Phase 1: 基础设施（第 1-2 周）

**目标**：目录重组 + 安装器升级 + 规范扩展

| 任务 | 描述 | 工时 |
|------|------|------|
| 1.1 目录迁移 | 将现有 17 个 Skill 迁移到分类子目录（tools/experts/creative/dev/writing） | 2h |
| 1.2 marketplace 更新 | 更新 `.claude-plugin/marketplace.json` 指向新路径 | 1h |
| 1.3 安装器 v2 | `manage_skills.py` 增加 codex/workbuddy target + category/platform 过滤 | 4h |
| 1.4 SKILL.md 扩展 | 为现有 17 个 Skill 添加扩展字段（category, platforms, metadata） | 2h |
| 1.5 模板更新 | 更新 template/ 目录，增加 expert-template 和 tool-template | 1h |
| 1.6 CI 脚本 | 编写 GitHub Actions 验证 SKILL.md 规范的 workflow | 2h |
| 1.7 上游同步测试 | 测试从 anthropics/skills merge 后目录不冲突 | 1h |

**交付物**：
- 重组后的目录结构
- 支持 5 平台的安装器
- CI 验证 workflow

### Phase 2: 核心专家 Skill（第 3-4 周）

**目标**：开发 3 个 P0 专家 Skill

| 任务 | 描述 | 工时 |
|------|------|------|
| 2.1 product-reviewer | 产品评审专家 Skill（含 PR 审查、Autoplan、Office Hours 模式） | 6h |
| 2.2 security-auditor | 安全审计专家 Skill（OWASP Top 10 检查表 + STRIDE 威胁建模框架） | 6h |
| 2.3 qa-engineer | QA 工程师 Skill（测试策略、发布检查清单、Canary 监控） | 6h |
| 2.4 专家协作协议 | 编写 3 个专家之间的协作协议文档（消息格式、任务传递） | 2h |
| 2.5 集成测试 | 在 Claude Code / Codex / WorkBuddy 三端分别测试 | 4h |

**交付物**：
- 3 个 P0 专家 Skill
- 协作协议文档
- 三端集成测试报告

### Phase 3: 扩展专家 Skill（第 5-6 周）

**目标**：开发 2 个 P1 专家 Skill + 3 个 P2 专家 Skill

| 任务 | 描述 | 工时 |
|------|------|------|
| 3.1 design-consultant | 设计顾问 Skill（设计系统审查 + 视觉评审框架） | 5h |
| 3.2 debug-investigator | 调试调查 Skill（根因分析方法论 + 健康检查协议） | 5h |
| 3.3 tech-writer | 技术文档 Skill（API 文档 + README + 变更日志模板） | 4h |
| 3.4 data-analyst | 数据分析 Skill（SQL 优化 + 可视化 + 报表生成） | 4h |
| 3.5 devops-engineer | DevOps Skill（CI/CD + Docker + K8s 策略） | 4h |
| 3.6 集成测试 | 全量 8 个专家在 5 个平台的测试 | 4h |

**交付物**：
- 8 个专家 Skill 全部完成
- 全平台集成测试报告

### Phase 4: 文档 + 生态 + 发布（第 7-8 周）

**目标**：完善文档、发布 v2.0、建立运营机制

| 任务 | 描述 | 工时 |
|------|------|------|
| 4.1 README v2 | 重写 README，覆盖新架构、5 平台安装、专家 Skill 介绍 | 3h |
| 4.2 贡献指南 | CONTRIBUTING.md，规范 Skill 开发流程 | 2h |
| 4.3 CHANGELOG | v2.0 变更日志 | 1h |
| 4.4 Plugin manifests | 生成 `.codex-plugin/plugin.json` 和 `.codebuddy-plugin/plugin.json` | 2h |
| 4.5 GitHub Release | 打 tag v2.0.0，发布 Release Notes | 1h |
| 4.6 Marketplace 发布 | 提交到 Codex marketplace（待开放）和 WorkBuddy marketplace | 2h |

**交付物**：
- v2.0.0 Release
- 5 平台 marketplace 入口
- 完整文档

---

## 4. 上游同步策略

### 4.1 当前状态
- `origin`: `git@github.com:macnversion/skills.git`
- `upstream`: `https://github.com/anthropics/skills.git`

### 4.2 同步方案
保持 `upstream` 跟踪，定期 merge 上游更新：

```bash
# 同步上游
git fetch upstream
git merge upstream/main

# 冲突处理：只可能在 skills/tools/ 下的文件冲突
# experts/ 是独立开发的，不会与上游冲突
```

### 4.3 目录隔离
- `skills/tools/` — 跟踪上游，上游更新自动同步
- `skills/experts/` — 纯自研，与上游零冲突
- `skills/creative/`、`skills/dev/`、`skills/writing/` — 上游迁移 + 自研扩展

### 4.4 迁移映射（旧路径 → 新路径）

| 旧路径 | 新路径 | 上游关系 |
|--------|--------|---------|
| `skills/docx/` | `skills/tools/docx/` | 上游同步 |
| `skills/pdf/` | `skills/tools/pdf/` | 上游同步 |
| `skills/pptx/` | `skills/tools/pptx/` | 上游同步 |
| `skills/xlsx/` | `skills/tools/xlsx/` | 上游同步 |
| `skills/algorithmic-art/` | `skills/creative/algorithmic-art/` | 上游同步 |
| `skills/canvas-design/` | `skills/creative/canvas-design/` | 上游同步 |
| `skills/frontend-design/` | `skills/creative/frontend-design/` | 上游同步 |
| `skills/slack-gif-creator/` | `skills/creative/slack-gif-creator/` | 上游同步 |
| `skills/web-artifacts-builder/` | `skills/creative/web-artifacts-builder/` | 上游同步 |
| `skills/claude-api/` | `skills/dev/claude-api/` | 上游同步 |
| `skills/mcp-builder/` | `skills/dev/mcp-builder/` | 上游同步 |
| `skills/skill-creator/` | `skills/dev/skill-creator/` | 上游同步 |
| `skills/webapp-testing/` | `skills/dev/webapp-testing/` | 上游同步 |
| `skills/doc-coauthoring/` | `skills/writing/doc-coauthoring/` | 上游同步 |
| `skills/internal-comms/` | `skills/writing/internal-comms/` | 上游同步 |
| `skills/theme-factory/` | `skills/writing/theme-factory/` | 上游同步 |
| `skills/brand-guidelines/` | `skills/writing/brand-guidelines/` | 上游同步 |
| （无） | `skills/experts/*` | 新增，独立 |

---

## 5. 风险与缓解

| 风险 | 严重度 | 缓解措施 |
|------|--------|---------|
| 目录迁移导致上游 merge 冲突 | 中 | 每次 merge 后手动解决，长期会稳定 |
| SKILL.md 扩展字段不被某些平台识别 | 低 | 扩展字段放在 `metadata` 里，平台忽略即可 |
| 专家 Skill 质量参差不齐 | 中 | 每个 Skill 用 skill-creator 的 eval 框架评估 |
| 安装器复杂度增加 | 中 | 充分单元测试 + 5 平台手动验证 |
| Codex marketplace 尚未开放 | 低 | 先支持本地安装，marketplace 开放后发布 |

---

## 6. 成功指标

| 指标 | 目标 |
|------|------|
| 平台覆盖 | 5 个平台（Claude Code / Codex / WorkBuddy / Open Code / Antigravity） |
| Skill 总数 | 25+（17 现有 + 8 专家） |
| SKILL.md 规范合规 | 100% 通过 `skills-ref validate` |
| 安装器测试覆盖 | 5 target × 3 command (install/list/remove) = 15 场景全通过 |
| 文档完整性 | README + CONTRIBUTING + CHANGELOG + 每个 Skill 的 README |

---

## 7. 下一步行动

| # | 行动 | 负责人 | 期限 |
|---|------|--------|------|
| 1 | 确认方案 C 后，创建 v2.0 分支 `feat/v2.0-architecture` | 项目负责人 | 立即 |
| 2 | 执行 Phase 1.1：目录迁移（17 个 Skill 迁移到分类目录） | 开发 | 第 1 周 |
| 3 | 执行 Phase 1.3：安装器升级（增加 codex/workbuddy target） | 开发 | 第 1 周 |
| 4 | 执行 Phase 1.4：现有 SKILL.md 添加扩展字段 | 开发 | 第 2 周 |
| 5 | Phase 1 完成后进行阶段性评审 | 全体 | 第 2 周末 |

---

> 本计划由软件工坊 AI 协作生成，关键决策请由工程负责人复核。
