# Good Skill Practice 指南

> 如何写出高质量的 Agent Skill——从评价标准到实战技巧的完整指南

---

## TL;DR

**好 Skill = 准触发 + 精指令 + 瘦上下文**。Description 决定生死（写不好 = 隐形），SKILL.md 主体控制质量（步骤化 > 散文），渐进式加载保效率（500 行以内，细节外移）。

---

## 一、五维评价模型

| 维度 | 权重 | 好的标准 | 差的标准 |
|------|------|----------|----------|
| **可发现性** | ⭐⭐⭐⭐⭐ | Description 精准覆盖触发场景，Agent 自动激活率 > 80% | Description 模糊，Skill 永远不被自动触发 |
| **指令质量** | ⭐⭐⭐⭐ | 步骤化、有模板、有示例、有陷阱提醒 | 大段散文，AI 读完了也不知道该做什么 |
| **上下文效率** | ⭐⭐⭐⭐ | SKILL.md < 500 行，详情在 references/ 按需加载 | 所有内容堆在主文件，token 浪费严重 |
| **可复现性** | ⭐⭐⭐ | 同样输入 → 稳定输出；脆弱操作用脚本兜底 | 每次执行结果差异大，依赖 AI 的"心情" |
| **跨平台性** | ⭐⭐ | 兼容 Claude Code / Cursor / Codex 等多平台 | 硬编码特定工具的专有语法 |

> 评分工具见 [skill-template/assets/skill-quality-scorecard.md](skill-template/assets/skill-quality-scorecard.md)

---

## 二、Description 写法：推销式 + 负面触发器

### 核心公式

```
[做什么] + [什么时候用] + [具体触发关键词] + [何时不用的边界]
```

### 为什么需要"推销式"

Agent 有**欠触发倾向**（该用 Skill 时不用），所以 Description 要覆盖尽可能多的触发场景，把边缘场景也囊括进来。Description 是 Skill 的"电梯演讲"——Agent 启动时只看到 `name` + `description`（约 100 tokens），3 秒内必须打动它。

### 正反例对比

| 级别 | 示例 | 评价 |
|------|------|------|
| ❌ 废话 | `Helps with PDFs.` | Agent 不知道什么时候该用 |
| ⚠️ 一般 | `PDF processing skill` | 有方向但不够具体 |
| ✅ 好的 | `Extract text and tables from PDF files, fill forms, merge documents. Use when working with PDF files or when the user mentions PDFs, forms, or document extraction.` | WHAT + WHEN 都有 |
| ✅✅ 最佳 | `Use this skill whenever the user wants to do anything with PDF files. This includes reading or extracting text/tables from PDFs, combining or merging multiple PDFs into one, splitting PDFs apart, rotating pages, adding watermarks, creating new PDFs, filling PDF forms. If the user mentions a .pdf file or asks to produce one, use this skill.` | 枚举场景 + 主动推广 |

### 负面触发器

明确告诉 Agent 什么时候**不要**用这个 Skill：

```yaml
description: "Creates and builds React components using Tailwind CSS.
Use when the user wants to update component styles or UI logic.
Don't use it for Vue, Svelte, or vanilla CSS projects."
```

---

## 三、渐进式三层加载

```
第 1 层：元数据（name + description）  ~100 tokens    启动时全量加载
第 2 层：SKILL.md 正文                 <5000 tokens   激活时加载
第 3 层：scripts/references/assets     按需           执行时按需加载
```

**好的 Skill 只在需要时才"膨胀"**——平时只占 100 tokens，激活后也保持在 5000 tokens 以内，深度执行时才加载参考文件。

### 行数/Token 预算

| 层级 | 行数建议 | Token 预算 | 加载时机 |
|------|----------|-----------|----------|
| 第 1 层 | 5-10 行 | ~100 | 启动时始终加载 |
| 第 2 层 | 100-400 行 | <5000 | 激活时加载 |
| 第 3 层 | 不限 | 不限 | 执行时按需加载 |

---

## 四、步骤化指令写法

### 对比：步骤式 vs 散文式

| 写法 | 示例 | 效果 |
|------|------|------|
| ❌ 散文式 | "你需要先分析文件，然后提取内容，注意编码问题……" | Agent 容易遗漏步骤、顺序混乱 |
| ✅ 步骤式 | "步骤 1：用 `python -m markitdown file.docx` 提取文本。步骤 2：如果提取失败，运行 `scripts/office/unpack.py` 解包 XML。" | Agent 严格按序执行，可验证 |

### 步骤式模板

```markdown
### 步骤 1：[步骤名称]
[具体操作指令]

**判断条件**：
- 如果 [条件 A] → 执行 [操作 A]
- 如果 [条件 B] → 执行 [操作 B]
- 默认 → 执行 [默认操作]

### 步骤 2：[步骤名称]
[具体操作指令]

运行命令：
`python scripts/xxx.py --input [输入]`
```

### 关键原则

1. **每步一个明确动作**，不要把多件事揉在一步里
2. **包含判断条件**，遇到分支用决策树，不用散文描述
3. **给出具体命令**，不要让 Agent 自己猜怎么调用
4. **说明"为什么"**，不只说"做什么"——LLM 理解原因后能更好地判断和泛化

---

## 五、脆弱操作用脚本兜底

### 原则

如果某个操作是**确定性的、重复的、容易出错的**——不要让 LLM 每次从零写代码，而是提供一个经过测试的脚本。

> **不要让 AI 每次都从零写 PDF 解析代码。**

### 什么操作该封装为脚本

| 特征 | 举例 | 是否该封装 |
|------|------|-----------|
| 确定性的文件校验 | 检查文件存在、非空、扩展名正确 | ✅ → `scripts/validate.sh` |
| 固定格式的数据转换 | JSON 字段重命名、排序、过滤 | ✅ → `scripts/transform.py` |
| 需要创意的写作 | 撰写文案、设计文案 | ❌ 让 AI 自由发挥 |
| 依赖主观判断的分析 | 评估设计质量 | ❌ 需要人类参与 |

### 脚本编写规范

- Bash 脚本：`#!/usr/bin/env bash` + `set -euo pipefail`
- Python 脚本：仅标准库，使用 argparse，头部有 docstring
- 退出码：0 = 成功，1 = 失败
- 脚本是微型 CLI，不是库代码

> 示例脚本见 [skill-template/scripts/validate.sh](skill-template/scripts/validate.sh) 和 [skill-template/scripts/transform.py](skill-template/scripts/transform.py)

---

## 六、常见反模式

### 1. 隐形 Skill

**症状**：从未被自动触发

**病因**：Description 太短或太模糊，Agent 无法判断何时该用

**疗法**：推销式 Description，枚举触发场景 + 关键词

### 2. 臃肿 Skill

**症状**：触发后 token 爆炸

**病因**：所有内容堆在 SKILL.md，没有用 references/

**疗法**：SKILL.md < 500 行，详情外移到 references/ 和 assets/

### 3. 散文 Skill

**症状**：Agent 执行结果不稳定

**病因**：没有步骤化指令，靠 AI 自由发挥

**疗法**：编号步骤 + 决策树 + 具体命令

### 4. 万能 Skill

**症状**：触发太频繁，不相关任务也激活

**病因**：Description 太宽泛，缺少负面触发器

**疗法**：加"不适用于 X 场景"的边界说明

### 5. 手册 Skill

**症状**：大段解释 AI 已有的知识，没有增量价值

**病因**：把 Skill 当教科书写，浪费上下文

**疗法**：只写 AI 不知道的东西——领域特定流程、项目特有约定、工具 API 细节

### 6. 孤立 Skill

**症状**：脆弱操作靠 AI 即兴写代码，每次结果不一致

**病因**：缺少 scripts/ 支撑

**疗法**：把确定性操作封装为脚本，Agent 直接调用

---

## 七、Description 优化检查清单

- [ ] 包含"做什么"（WHAT）
- [ ] 包含"什么时候用"（WHEN）
- [ ] 列举了 3+ 种用户可能的说法
- [ ] 包含文件格式关键词（如 .pdf, .docx）
- [ ] 包含同义词/近义词触发词
- [ ] 包含负面触发器（"不适用于 X"）
- [ ] 没有超过 1024 字符
- [ ] 用第三人称写
- [ ] 稍微"推销式"（因为 Agent 倾向欠触发）

---

## 八、实战案例对比

### 8.1 Description 对比

#### 差 → 好

| 原始 | 问题 | 改进 |
|------|------|------|
| `A skill for code stuff` | 完全无法触发 | `Review code changes for security vulnerabilities, style violations, and best practice violations. Use when the user asks for code review, wants feedback on their code, or mentions PR review.` |
| `Helps with deployment` | 太模糊 | `Deploy applications to staging and production environments. Use when the user wants to deploy, push to production, release, or ship their code. Supports Docker, Kubernetes, and serverless deployments.` |
| `Data analysis toolkit` | 没有触发场景 | `Analyze datasets, create visualizations, and generate statistical reports. Use when the user mentions data analysis, wants charts or graphs, asks about correlations, or provides CSV/Excel files to analyze.` |

#### 优秀案例剖析

**pdf Skill（Anthropic 官方）**：
```yaml
name: pdf
description: "Use this skill whenever the user wants to do anything with PDF files.
This includes reading or extracting text/tables from PDFs, combining or merging
multiple PDFs into one, splitting PDFs apart, rotating pages, adding watermarks,
creating new PDFs, filling PDF forms. If the user mentions a .pdf file or asks
to produce one, use this skill."
```

优点：
- ✅ 枚举了几乎所有 PDF 相关场景
- ✅ "whenever the user wants to do **anything** with PDF"——推销式写法
- ✅ "If the user mentions a .pdf file"——包含间接触发条件
- ✅ 主体 < 300 行，高级功能指向 references/
- ✅ 附带 scripts/ 处理脆弱操作

**frontend-design Skill**：
```yaml
description: "Create distinctive, production-grade frontend interfaces with high
design quality. Use this skill when the user asks to build web components, pages,
artifacts, posters, or applications (examples include websites, landing pages,
dashboards, React components, HTML/CSS layouts, or when styling/beautifying any
web UI). Generates creative, polished code and UI design that avoids generic
AI aesthetics."
```

优点：
- ✅ 大量列举触发场景
- ✅ 区分了自身价值（"avoids generic AI aesthetics"）
- ✅ 主体指令清晰：先做 Design Thinking → 再编码

### 8.2 Skill 结构对比

#### 差的结构

```
my-skill/
├── SKILL.md        # 1200 行，所有内容堆在一起
└── (没有 scripts/, references/, assets/)
```

问题：token 爆炸、脆弱操作无脚本兜底、AI 每次从零写确定性代码。

#### 好的结构

```
my-skill/
├── SKILL.md        # < 500 行，核心指令 + 外移引用
├── scripts/
│   ├── validate.sh # 文件校验，确定性操作
│   └── extract.py  # 数据提取，确定性操作
├── references/
│   └── REFERENCE.md # 详细步骤/参数说明
└── assets/
    └── template.json # 输出模板
```

优点：上下文精瘦、脆弱操作有脚本兜底、详情按需加载。

> 完整模板见 [skill-template/SKILL.md](skill-template/SKILL.md)

---

## 九、何时拆分 Skill

当出现以下情况时，考虑将一个 Skill 拆分为多个：

1. **一个 Skill 描述超过 3 个不相关任务**——如果触发后用户还要进一步澄清"你要用哪个功能"，说明该拆了
2. **触发条件过于宽泛**——激活后用户还要进一步澄清，浪费上下文
3. **SKILL.md 超过 1000 行**——即使外移了 references/ 仍然超长，说明职责太多
4. **两个功能几乎没有重叠的触发场景**——它们本来就是两个 Skill

### 拆分示例

❌ 一个 `office-docs` Skill 处理 PDF + DOCX + PPTX → 太宽泛，触发混乱

✅ 拆分为 `pdf` + `docx` + `pptx` 三个独立 Skill → 各自精准触发

---

## 附录：Skills 生态全景

### Skills vs 其他机制

| 维度 | Skills | CLAUDE.md / Rules | MCP Server | Plugin |
|------|--------|-------------------|------------|--------|
| 本质 | 纯 prompt + 资源 | 纯文本规则 | 外部工具接口 | 带代码的扩展 |
| 加载方式 | 按需加载 | 始终加载 | 按需调用 | 安装后常驻 |
| 上下文占用 | 极低（~100 tokens 闲置时） | 持续占用 | 仅调用时 | 持续占用 |
| 创建门槛 | 几分钟 | 低 | 中（需写服务器） | 高（需写代码） |
| 适用内容 | 流程/知识/模板 | 全局约定 | 外部 API/服务 | 新工具/事件 |
| 互操作 | 跨 Agent 复用 | 仅限特定 Agent | 跨 Agent 复用 | 平台特定 |

### YAML Frontmatter 字段速查

| 字段 | 必需 | 约束 | 说明 |
|------|------|------|------|
| `name` | ✅ | ≤64 字符，hyphen-case，与目录名一致 | 全局标识符 |
| `description` | ✅ | ≤1024 字符 | 触发核心：WHAT + WHEN + 关键词 |
| `license` | ❌ | — | 许可证声明 |
| `compatibility` | ❌ | ≤500 字符 | 环境依赖说明 |
| `metadata` | ❌ | 键值对 | 附加元数据 |
| `allowed-tools` | ❌ | 空格分隔 | 预批准工具列表（实验性） |
| `disable-model-invocation` | ❌ | true/false | 仅手动调用 |
