---
# ============================================================
# SKILL.md 模板 — 按注释填空即可
# ============================================================
# name: 必须与目录名完全一致，hyphen-case（小写字母+数字+连字符）
# 示例：pdf, mcp-builder, frontend-design
name: your-skill-name

# description: 最多 1024 字符，Skill 的"电梯演讲"
# 公式：[做什么] + [什么时候用] + [具体触发关键词] + [何时不用的边界]
# 写法：推销式（因为 Agent 倾向欠触发），枚举尽可能多的触发场景
# 正例："Use this skill whenever the user wants to do anything with PDF files. This includes reading or extracting text/tables from PDFs, combining or merging multiple PDFs into one, splitting PDFs apart, rotating pages, adding watermarks, creating new PDFs, filling PDF forms. If the user mentions a .pdf file or asks to produce one, use this skill."
# 反例："Helps with PDFs."
description: >-
  [在此填写：这个 Skill 让 Agent 能做什么]。
  Use when [在此填写：什么时候该触发]。
  Triggers include [在此填写：用户可能的说法/关键词]。
  Do not use for [在此填写：何时不该触发的边界]。

# allowed-tools: 预批准的工具列表（空格分隔，实验性功能）
# 留空 = 不限制，或明确列出如：Read Write Bash
allowed-tools:
---

# [Skill 标题]

## 概述

<!-- 用 2-3 句话说清楚这个 Skill 的核心价值 -->
<!-- 好的概述：让 Agent 在 10 秒内理解"这个 Skill 能帮我做什么" -->

[在此填写：这个 Skill 解决什么问题，核心能力是什么，与现有方案的区别。]

## 快速参考

<!-- 表格形式，一目了然，方便 Agent 快速查阅 -->

| 项目 | 说明 |
|------|------|
| **用途** | [一句话概括] |
| **输入** | [接受什么输入] |
| **输出** | [产生什么输出] |
| **前置条件** | [需要什么环境/依赖] |
| **关键脚本** | `scripts/validate.sh` — [用途说明] |

## 步骤化指令

<!-- 核心部分：Agent 按编号顺序执行 -->
<!-- 每步包含：做什么 + 怎么做 + 判断条件 -->
<!-- 遇到分支用决策树（if/else），不用散文描述 -->

### 步骤 1：[步骤名称]

<!-- 明确的动作指令 -->

[在此填写具体操作。]

**判断条件**：

- 如果 [条件 A] → 执行 [操作 A]
- 如果 [条件 B] → 执行 [操作 B]
- 默认 → 执行 [默认操作]

### 步骤 2：[步骤名称]

[在此填写具体操作。]

运行命令：
```bash
python scripts/transform.py --input [输入文件]
```

### 步骤 3：[步骤名称]

[在此填写具体操作。]

**验证**：
```bash
bash scripts/validate.sh [输出文件]
```

### 步骤 4：[步骤名称]

[在此填写具体操作。]

### 步骤 5：[步骤名称]（可选）

[在此填写可选步骤。]

## 常见陷阱

<!-- 每条包含：⚠️ 陷阱描述 + 为什么会出问题 + 正确做法 -->
<!-- "为什么"很重要：LLM 理解原因后能更好地判断和泛化 -->

- ⚠️ **[陷阱名称]**：[错误做法]
  - **为什么**：[原因说明]
  - **正确做法**：[应该怎么做]

- ⚠️ **[陷阱名称]**：[错误做法]
  - **为什么**：[原因说明]
  - **正确做法**：[应该怎么做]

- ⚠️ **[陷阱名称]**：[错误做法]
  - **为什么**：[原因说明]
  - **正确做法**：[应该怎么做]

- ⚠️ **[陷阱名称]**：[错误做法]
  - **为什么**：[原因说明]
  - **正确做法**：[应该怎么做]

- ⚠️ **[陷阱名称]**：[错误做法]
  - **为什么**：[原因说明]
  - **正确做法**：[应该怎么做]

## 示例

### 示例 1：[场景描述]

**输入**：
```
[示例输入内容]
```

**输出**：
```
[示例输出内容]
```

### 示例 2：[场景描述]

**输入**：
```
[示例输入内容]
```

**输出**：
```
[示例输出内容]
```

## 外移引用

<!-- 核心原则：SKILL.md < 500 行，详情外移 -->
<!-- 用相对路径引用，references/ 保持一层深度 -->

| 资源 | 路径 | 用途 |
|------|------|------|
| 详细参考 | [references/REFERENCE.md](references/REFERENCE.md) | [补充说明] |
| 输出模板 | [assets/output-template.json](assets/output-template.json) | [用途说明] |
| 质量评分 | [assets/skill-quality-scorecard.md](assets/skill-quality-scorecard.md) | 五维评价打分工具 |
