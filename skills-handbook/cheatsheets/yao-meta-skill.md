# yao-meta-skill · 速查表

> 一个**重量级元 skill**：把"创建、重构、评估、打包、治理 agent skill"本身做成一套带方法论、门禁、证据链的工程体系（自称 Skill OS）。比 `skill-creator` / `writing-skills` 更重、更偏团队级/生产级。

## 基本信息
- **用途一句话**：从工作流/提示词/转录/文档/笔记里，工程化地产出、评估、打包、分发可复用 skill，并附带治理证据。
- **类别**：元能力 / skill 工程
- **版本**：v1.1.0（maturity: `governed`，lifecycle: `library`，按季度评审）
- **安装平台**：Claude Code ☐ | OpenCode ☐ | Codex ✅ | ZCode ✅（均为软链）
- **源文件**：`~/CodeSpace/github_fork_project/yao-meta-skill/`（软链来源，自有 git 仓库）
- **是否在 inventory 中登记**：✅

## 什么时候用（触发场景）
- 要把**重复工作流/提示词**沉淀成可复用 skill 时
- 要**重构、改进**已有 skill，或做触发/输出评测（eval）时
- 需要**团队级、可分发**的 skill 包（含打包、注册、信任报告）时
- 涉及**高信任/策略敏感/发布关键**（governed）skill 时

> **何时不要用**：一次性、无可复用产出契约的工作——本 skill 明确建议"不要创建 skill"。

## 四种运行模式（Operating Modes）
| 模式 | 场景 | 重量 |
|------|------|------|
| `Scaffold` | 探索性/个人用 | 最轻 |
| `Production` | 团队复用 | 中 |
| `Library` | 共享基础设施（当前定位） | 中重 |
| `Governed` | 高信任/策略敏感/发布关键 | 最重，跑全套门禁 |

## 核心产出契约（Output Contract）
默认产出：`SKILL.md` + 对齐的 `agents/interface.yaml` + 合理资产 + 边界/排除项/门禁/下一步的简短总结。

## 紧凑工作流（Compact Workflow）
1. 判断是否真该建 skill（一次性则不做）
2. 捕获：任务、产出、排除项、约束、标准、最轻可行流程
3. 按序扫描 references：外部基准 → 用户源 → 本地适配；只暴露不确定或冲突
4. 早写 `description`，测路由质量，再按需加文件夹和门禁
5. 按需加：输出风险、产物设计、提示词质量、系统模型、下一步

## 关键命令 / 验证
```bash
# 默认全量验证（改动后声称完成前必跑）
make ci-test

# 聚焦验证（先小后全）
python3 tests/verify_yao_cli.py            # CLI 改动
python3 tests/verify_operator_ux.py        # 操作 UX
python3 tests/verify_skill_overview.py     # skill 总览报告
python3 tests/verify_review_studio.py      # Review Studio
python3 tests/verify_trust_check.py        # 信任/脚本清单
python3 tests/verify_package_verification.py && python3 tests/verify_registry_audit.py  # 打包/注册
```

## 目录结构（理解它产出什么）
```
SKILL.md          # 精简的公共触发面 + 工作流 + 门禁
references/       # 稳定方法论/操作指南（30+ 篇 doctrine）
scripts/          # 可执行逻辑：报告生成器、编译器、门禁、CLI（150+ 脚本）
evals/            # 触发/输出/打包/语义/回归评测夹具
skill-ir/         # 平台中立的 skill 契约
agents/interface.yaml  # 可移植运行时与信任元数据
security/         # 脚本/依赖/网络/权限/信任策略
registry/         # 包元数据、可安装性、兼容性证据
skill_atlas/      # 组合目录、路由重叠、所有权、陈旧 skill 证据
reports/          # 生成的评审/信任/一致性/注册/发布证据
```

## ⚠️ 坑 / 注意事项
- **重**：它是 governed 级框架，全套门禁很多（Skill IR、编译器、触发/输出 eval、Atlas、一致性、信任、注册、升级、漂移、豁免、Review Studio）。小需求别上全套。
- **证据不可伪造**：governed 包要求 `trust report`、`reports/output_quality_scorecard.md`，缺失项标 `missing evidence`，禁止编造。
- **审计标签要原样保留**：`file-backed fixture`、`input_files`、`output contract`、`rollback boundary` 等。
- **与 skill-creator / writing-skills 的区别**：
  - `skill-creator`（本仓库）：轻量、单文件导向、适合快速写 SKILL.md
  - `writing-skills`（superpowers 内）：偏最佳实践纪律
  - `yao-meta-skill`：偏工程化/治理/团队分发，最重
- **软链跟随源仓库**：Codex / ZCode 装的都是软链，改源仓库即生效，但要注意两平台指向同一份。

## 相关
- 关联：`skill-creator`（轻量替代）、`writing-skills`（superpowers 内）
- 方法论入口：`references/skill-engineering-method.md`、`references/operating-modes.md`
- 安装快照：[`../snapshots/codex.md`](../snapshots/codex.md) · [`../snapshots/zcode.md`](../snapshots/zcode.md)
