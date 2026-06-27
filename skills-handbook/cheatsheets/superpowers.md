# superpowers · 速查表（14 子 skill 系列）

> superpowers 不是一个单 skill，而是一套**开发流程编排 skill 合集**，强制把"想清楚 → 写计划 → TDD 实现 → 验证 → 评审 → 收尾"串成纪律性工作流。装一个包，14 个子 skill 全部可用。

## 基本信息
- **用途一句话**：把软件开发的最佳实践（先意图、先计划、先测试、先验证、后断言）固化成可被 Agent 自动加载的 skill 流水线。
- **类别**：开发流程 / 元能力
- **安装平台**：Claude Code ☐ | OpenCode ✅（软链） | Codex ☐ | ZCode ✅（插件市场 v5.1.0）
- **源文件**：
  - ZCode：`~/.zcode/cli/plugins/cache/zcode-plugins-official/superpowers/5.1.0/skills/<子skill>/SKILL.md`
  - OpenCode：`~/.config/opencode/superpowers/skills/`（软链来源）
- **是否在 inventory 中登记**：✅

## 核心理念（记住这一句）
> **evidence before assertions** —— 任何"完成/修好/通过"的断言，必须先有命令输出作为证据。

## 14 个子 skill 速查（按使用时机排序）

### ① 对话/任务启动时
| 子 skill | 什么时候用 | 一句话 |
|----------|-----------|--------|
| `using-superpowers` | **每次对话开始** | 强制要求：响应前（含澄清提问）先用 Skill 工具找 skill。入口/调度器。 |
| `brainstorming` | **任何创造性工作之前** | 写功能/组件/改行为前，先探索意图、需求、设计。MUST 级别。 |

### ② 规划阶段
| 子 skill | 什么时候用 | 一句话 |
|----------|-----------|--------|
| `writing-plans` | 有 spec/需求、多步任务、**动手写代码前** | 把多步任务写成实施计划。 |
| `executing-plans` | 有已写好的计划、要在**新会话**带检查点执行 | 跨会话执行计划，带评审检查点。 |

### ③ 实现阶段
| 子 skill | 什么时候用 | 一句话 |
|----------|-----------|--------|
| `using-git-worktrees` | 需要隔离工作区、或执行计划前 | 用原生工具或 git worktree 建隔离环境。 |
| `test-driven-development` | **实现任何功能/修 bug 前** | 先写测试再写实现。 |
| `subagent-driven-development` | 在**当前会话**执行含独立任务的计划 | 用子 agent 并行推进独立任务。 |
| `dispatching-parallel-agents` | 面对 **2+ 个无依赖的独立任务** | 派发并行 agent。 |

### ④ 调试阶段
| 子 skill | 什么时候用 | 一句话 |
|----------|-----------|--------|
| `systematic-debugging` | 遇到任何 bug/测试失败/异常行为、**提出修复前** | 系统化定位根因，禁止瞎猜式修补。 |

### ⑤ 验证与评审
| 子 skill | 什么时候用 | 一句话 |
|----------|-----------|--------|
| `verification-before-completion` | **声称"完成/修好/通过"之前**，提交/开 PR 前 | 必须跑验证命令并确认输出，evidence before assertions。 |
| `requesting-code-review` | 完成任务/大功能后、合并前 | 请求评审，核对是否满足需求。 |
| `receiving-code-review` | 收到评审反馈、**实施建议前** | 技术严谨地核对反馈，拒绝表演式赞同或盲从。 |

### ⑥ 收尾阶段
| 子 skill | 什么时候用 | 一句话 |
|----------|-----------|--------|
| `finishing-a-development-branch` | 实现完成、测试通过、要决定如何集成 | 结构化给出 merge / PR / cleanup 选项。 |

### ⑦ 元能力
| 子 skill | 什么时候用 | 一句话 |
|----------|-----------|--------|
| `writing-skills` | 创建/编辑/部署前验证 skill | superpowers 自举用——写 skill 的 skill。 |

## 典型完整流程（一个 feature 的全周期）
```
using-superpowers（开场找 skill）
  → brainstorming（先想清楚意图）
    → writing-plans（写成计划）
      → using-git-worktrees（隔离环境）
        → executing-plans / subagent-driven-development（执行）
          → test-driven-development（每步先测试）
          → systematic-debugging（出错时）
        → verification-before-completion（验证后才能说"完成"）
      → requesting-code-review（请评审）
      → receiving-code-review（严谨对待反馈）
    → finishing-a-development-branch（决定 merge/PR/cleanup）
```

## 怎么用
- **无需手动触发**：装了 superpowers 后，各子 skill 按自身 description 在合适时机被自动加载（如 `using-superpowers` 每次开场）。
- **手动调用**：在对话里说 `/using-superpowers`、`/brainstorming` 等斜杠命令（视平台支持），或直接描述场景（"我要加个新功能"→触发 brainstorming）。
- **触发关键词**：plan、feature、bug、test、review、verify、merge、worktree。

## ⚠️ 坑 / 注意事项
- **纪律性强 = 可能"啰嗦"**：它会强制走完整流程，小任务可能觉得重。一次性脚本类工作可跳过。
- `using-superpowers` 要求"响应前先找 skill"，开场会有一个工具调用开销——这是设计，不是 bug。
- **版本敏感**：ZCode 装的是 v5.1.0，OpenCode 是软链跟随源仓库，两者可能版本不一致，行为有差异时以各自 SKILL.md 为准。
- 子 skill 之间有**顺序依赖**（如 executing-plans 依赖 writing-plans 产物），跳步会失败。

## 相关
- 关联：`skill-creator`（本仓库的 skill 创建器，与 `writing-skills` 功能重叠但实现不同）
- 安装快照：[`../snapshots/zcode.md`](../snapshots/zcode.md) · [`../snapshots/opencode.md`](../snapshots/opencode.md)
