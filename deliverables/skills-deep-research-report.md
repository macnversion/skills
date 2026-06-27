# Skills 深度调研报告：什么算好 Skill & 怎么写出好 Skill

> 调研时间：2026-05-19 | 覆盖信息源：agentskills.io 官方规范、Anthropic 官方 skill-creator、mgechev/skills-best-practices、6+ 篇深度技术文章、16 个已发布 Skill 实例

---

## TL;DR

**好 Skill = 准触发 + 精指令 + 瘦上下文**。Description 决定生死（写不好 = 隐形），SKILL.md 主体控制质量（步骤化 > 散文），渐进式加载保效率（500 行以内，细节外移）。

---

## 第一部分：什么算是一个好的 Skill？

### 1.1 好 Skill 的五维评价模型

| 维度 | 权重 | 好的标准 | 差的标准 |
|------|------|----------|----------|
| **可发现性** | ⭐⭐⭐⭐⭐ | Description 精准覆盖触发场景，Agent 自动激活率 > 80% | Description 模糊，Skill 永远不被自动触发 |
| **指令质量** | ⭐⭐⭐⭐ | 步骤化、有模板、有示例、有陷阱提醒 | 大段散文，AI 读完了也不知道该做什么 |
| **上下文效率** | ⭐⭐⭐⭐ | SKILL.md < 500 行，详情在 references/ 按需加载 | 所有内容堆在主文件，token 浪费严重 |
| **可复现性** | ⭐⭐⭐ | 同样输入 → 稳定输出；脆弱操作用脚本兜底 | 每次执行结果差异大，依赖 AI 的"心情" |
| **跨平台性** | ⭐⭐ | 兼容 Claude Code / Cursor / Codex 等多平台 | 硬编码特定工具的专有语法 |

### 1.2 好 Skill 的核心特征（展开）

#### ① 精准触发：Description 是生死线

> **如果 Skill 没有触发，问题几乎从来不在指令，而在 description。**

Agent 启动时只看到 `name` + `description`（约 100 tokens）。这是 Skill 的"电梯演讲"——3 秒内打动 Agent。

**好 Description 的公式：**
```
[做什么] + [什么时候用] + [具体触发关键词] + [何时不用的边界]
```

| 级别 | 示例 | 评价 |
|------|------|------|
| ❌ 废话 | `Helps with PDFs.` | Agent 不知道什么时候该用 |
| ⚠️ 一般 | `PDF processing skill` | 有方向但不够具体 |
| ✅ 好的 | `Extract text and tables from PDF files, fill forms, merge documents. Use when working with PDF files or when the user mentions PDFs, forms, or document extraction.` | WHAT + WHEN 都有 |
| ✅✅ 最佳 | `Use this skill whenever the user wants to do anything with PDF files. This includes reading or extracting text/tables from PDFs, combining or merging multiple PDFs into one, splitting PDFs apart, rotating pages, adding watermarks, creating new PDFs, filling PDF forms. If the user mentions a .pdf file or asks to produce one, use this skill.` | 枚举场景 + 主动推广 |

**关键洞察**：Claude 有"欠触发"倾向（该用 Skill 时不用），所以 Description 要**稍微"推销"自己**——把边缘场景也覆盖进来。

#### ② 精瘦指令：只写 AI 不知道的东西

> 上下文窗口是公共资源。Skill 与对话历史、其他 Skill、用户请求共享这个空间。

**原则：默认假设 AI 已经很聪明，只添加增量知识。**

| 内容类型 | 是否该写 | 原因 |
|----------|----------|------|
| 特定领域的操作流程 | ✅ | AI 不知道你的团队怎么做事 |
| 具体工具的 API 用法 | ✅ | 细节容易错，需要精确指导 |
| 项目特有的约定/命名规则 | ✅ | AI 无法推断 |
| 通用编程知识 | ❌ | AI 已经知道了 |
| 基础概念解释 | ❌ | 浪费 token |

#### ③ 渐进式加载：三层架构

```
第 1 层：元数据（name + description）  ~100 tokens    启动时全量加载
第 2 层：SKILL.md 正文                 <5000 tokens   激活时加载
第 3 层：scripts/references/assets     按需           执行时按需加载
```

**好的 Skill 只在需要时才"膨胀"**——平时只占 100 tokens，激活后也保持在 5000 tokens 以内，深度执行时才加载参考文件。

#### ④ 步骤化 > 散文

| 写法 | 效果 |
|------|------|
| 散文式："你需要先分析文件，然后提取内容，注意编码问题……" | Agent 容易遗漏步骤、顺序混乱 |
| 步骤式："步骤1：用 `python -m markitdown file.docx` 提取文本。步骤2：如果提取失败，运行 `scripts/office/unpack.py` 解包 XML。" | Agent 严格按序执行，可验证 |

#### ⑤ 脆弱操作用脚本

如果某个操作是**确定性的、重复的、容易出错的**——不要让 LLM 每次从零写代码，而是提供一个经过测试的脚本。

**典型案例**：PDF Skill 里有 `scripts/thumbnail.py`，PPTX Skill 里有 `scripts/office/unpack.py`。Agent 直接调用，不重新发明轮子。

### 1.3 差 Skill 的典型画像

| 反模式 | 症状 | 病因 |
|--------|------|------|
| **隐形 Skill** | 从未被自动触发 | Description 太短/太模糊 |
| **臃肿 Skill** | 触发后 token 爆炸 | 所有内容堆在 SKILL.md，没有用 references/ |
| **散文 Skill** | Agent 执行结果不稳定 | 没有步骤化指令，靠 AI 自由发挥 |
| **万能 Skill** | 触发太频繁，不相关任务也激活 | Description 太宽泛，缺少负面触发器 |
| **手册 Skill** | 大段解释 AI 已有的知识 | 没有增量价值，浪费上下文 |
| **孤立 Skill** | 缺少脚本支撑，脆弱操作靠 AI 即兴写 | 应该把确定性操作封装为脚本 |

---

## 第二部分：怎么写出一个好的 Skill？

### 2.1 写作前：判断要不要写

**写 Skill 的信号**：
- 你反复粘贴同一段指令到对话框
- 你有一个多步流程每次都要手动提醒 AI
- 你有一套 checklist 需要每次执行
- 你的项目有特定约定，AI 经常忘记

**不需要写 Skill 的情况**：
- AI 已经能可靠完成的简单任务
- 一次性需求，不需要复用
- 只是通用编程知识，没有领域特殊性

### 2.2 写作流程：六步法

```
① 确定意图 → ② 研究 → ③ 写 SKILL.md → ④ 测试 → ⑤ 迭代 → ⑥ 优化 Description
```

#### 第 1 步：确定意图

回答四个问题：

| 问题 | 示例 |
|------|------|
| 这个 Skill 让 Agent 能做什么？ | "生成符合团队规范的 Git 提交信息" |
| 什么时候该触发？ | "用户要提交代码、写 commit message、问怎么提交" |
| 期望的输出格式？ | "Conventional Commits 格式的提交信息" |
| 是否需要测试用例？ | 有客观标准的（代码生成、文件转换）→ 需要；主观评价的（写作风格、设计）→ 通常不需要 |

#### 第 2 步：研究

- 检查是否已有类似 Skill（避免重复造轮子）
- 收集领域知识、API 文档、最佳实践
- 识别边缘情况和常见陷阱

#### 第 3 步：写 SKILL.md

这是核心环节，按以下结构组织：

```markdown
---
name: your-skill-name          # hyphen-case，与目录名一致
description: [WHAT] + [WHEN] + [关键词] + [边界]   # 最多 1024 字符
---

# Skill 标题

## 概述（2-3 句话说清楚）

## 快速参考（表格形式，一目了然）

## 详细步骤
### 步骤 1：xxx
### 步骤 2：xxx
...

## 常见陷阱
- ⚠️ 不要用 Unicode 下标字符，渲染会出黑块
- ⚠️ 动态网页必须等 `networkidle`

## 示例
**输入：** xxx
**输出：** xxx
```

#### 第 4 步：测试

用 2-3 个**真实用户会说的**提示词测试，不是抽象的测试用例：

| 好的测试提示 | 差的测试提示 |
|-------------|-------------|
| "帮我把这个 xlsx 转成 pdf" | "格式化数据" |
| "老板发了个 Q4 销售 xlsx，要我加一列利润率" | "提取文本" |

#### 第 5 步：迭代改进

根据测试结果修改，关注三个方向：
- **触发率**：Skill 是否在应该触发时触发了？
- **执行质量**：Agent 是否按预期执行了？
- **上下文消耗**：是否浪费了不必要的 token？

#### 第 6 步：优化 Description

这是写 Skill 最关键的收尾步骤。方法：
1. 生成 20 个测试查询（10 个应该触发 + 10 个不应触发）
2. 让 LLM 只看 description 判断是否触发
3. 根据误触发/漏触发调整 description
4. 迭代直到准确率满意

### 2.3 SKILL.md 编写核心技巧

#### 技巧 1：Description 的"推销式"写法

```yaml
# ❌ 保守写法
description: Guide for creating dashboards.

# ✅ 推销式写法
description: Create distinctive, production-grade frontend interfaces with high design quality. Use this skill when the user asks to build web components, pages, artifacts, posters, or applications (examples include websites, landing pages, dashboards, React components, HTML/CSS layouts, or when styling/beautifying any web UI).
```

**为什么**：因为 Agent 有"欠触发"倾向，Description 要覆盖尽可能多的触发场景。

#### 技巧 2：加负面触发器

明确告诉 Agent 什么时候**不要**用这个 Skill：

```yaml
description: "Creates and builds React components using Tailwind CSS. Use when the user wants to update component styles or UI logic. Don't use it for Vue, Svelte, or vanilla CSS projects."
```

#### 技巧 3：步骤式指令 + 决策树

```markdown
## 工作流程

1. 判断输入类型：
   - 静态 HTML → 直接读取选择器
   - 动态网页 → 先截图侦察，再操作
2. 如果是动态网页：
   - 运行 `python scripts/with_server.py`
   - 等待 `networkidle`
3. 执行操作...

```

而不是："你需要先看看是什么类型的页面，然后根据情况来操作……"

#### 技巧 4：提供具体模板

Agent 非常擅长模式匹配。与其用几段话描述输出应该是什么样，不如直接给模板：

```markdown
## 输出格式
ALWAYS use this exact template:
# [标题]
## 摘要
## 关键发现
## 建议
```

#### 技巧 5：把大块内容外移到 references/

```markdown
<!-- SKILL.md 中 -->
## 高级操作
详见 [REFERENCE.md](references/REFERENCE.md)

## PDF 表单填写
详见 [FORMS.md](references/FORMS.md)
```

**规则**：
- SKILL.md < 500 行
- references/ 文件保持一层深度（不要 `references/db/v1/schema.md`）
- 用相对路径引用

#### 技巧 6：用脚本处理确定性操作

```markdown
## 读取内容
运行：`python -m markitdown presentation.pptx`

## 生成缩略图
运行：`python scripts/thumbnail.py presentation.pptx`
```

**不要让 AI 每次都从零写 PDF 解析代码。**

#### 技巧 7：说明"为什么"，不只说"做什么"

```markdown
<!-- ❌ 只说做什么 -->
NEVER use Unicode subscript characters.

<!-- ✅ 说明为什么 -->
NEVER use Unicode subscript characters (₀₁₂₃) in ReportLab PDFs.
The built-in fonts do not include these glyphs, causing them to
render as solid black boxes. Instead use ReportLab's <sub> tags.
```

LLM 很聪明，当你解释了原因，它能更好地判断和泛化。

#### 技巧 8：匹配自由度与场景

| 场景类型 | 自由度 | 指令方式 |
|----------|--------|----------|
| 安全关键（数据库迁移） | 低 | 精确脚本 + 严格步骤 |
| 有首选模式（报告生成） | 中 | 模板 + 允许变化 |
| 创意领域（UI 设计） | 高 | 方向性指导 + 灵感参考 |

#### 技巧 9：教 Agent 自我验证

```markdown
## 验证步骤
创建文件后，运行验证：
```bash
python scripts/office/validate.py doc.docx
```
如果验证失败，解包 → 修复 XML → 重新打包。
```

#### 技巧 10：术语一致性

全篇统一使用同一个术语指代同一个概念，不要混用：
- ❌ "API 端点" / "URL" / "路由" 随意切换
- ✅ 全文统一使用 "API 端点"

### 2.4 目录结构最佳实践

```
my-skill/
├── SKILL.md                    # 必需：元数据 + 核心指令（< 500 行）
├── scripts/                    # 可选：确定性脚本
│   ├── extract.py              # 自包含，有描述性错误信息
│   └── validate.sh             # 脚本是微型 CLI，不是库代码
├── references/                 # 可选：补充上下文
│   ├── REFERENCE.md            # 详细技术参考
│   └── api-docs.md             # 领域特定文档
└── assets/                     # 可选：输出模板/资源
    ├── template.json           # 结构模板
    └── schema.xsd              # 验证模式
```

**关键约束**：
- `name` 字段必须与目录名完全一致
- 只允许小写字母 + 数字 + 连字符（hyphen-case）
- `references/` 下保持一层深度
- `scripts/` 里是单一用途的脚本，不是库

### 2.5 四种 Skill 内容类型

| 类型 | 用途 | 典型例子 |
|------|------|----------|
| **Reference** | 提供知识：约定、模式、风格指南 | API 设计规范、团队代码约定 |
| **Task** | 逐步指令：部署、提交、代码生成 | Git 提交流程、部署 checklist |
| **Template** | 按既定结构填空 | 周报模板、PR 描述模板 |
| **Workflow** | 多步流程 + 子 Agent | 研究类任务隔离、深度调研 |

### 2.6 常见错误清单

| # | 错误 | 正确做法 |
|---|------|----------|
| 1 | Description 只写"做什么"，不写"什么时候用" | 同时包含 WHAT + WHEN |
| 2 | 文件夹名和 name 字段不一致 | 严格保持一致 |
| 3 | SKILL.md 超过 500 行 | 核心指令在主文件，详情移至 references/ |
| 4 | 用 Windows 路径 `scripts\helper.py` | 统一用 `scripts/helper.py` |
| 5 | 散文式指令 | 步骤编号 + 决策树 |
| 6 | 让 AI 从头写确定性代码 | 提供 scripts/ 脚本 |
| 7 | 缺少负面触发器 | 加上"不适用于 X 场景" |
| 8 | 在 SKILL.md 内嵌大型配置 | 移至 assets/ 或 references/ |
| 9 | 术语不一致 | 全文统一术语 |
| 10 | 没有测试就发布 | 至少用 2-3 个真实提示测试 |

### 2.7 何时拆分 Skill

- 一个 Skill 描述超过 **3 个不相关任务**
- 触发条件过于宽泛，激活后用户还要进一步澄清
- SKILL.md 超过 **1000 行**
- 两个功能几乎没有重叠的触发场景

---

## 第三部分：实战案例对比

### 3.1 优秀 Skill 解剖

#### 案例 1：pdf Skill（Anthropic 官方）

```yaml
name: pdf
description: "Use this skill whenever the user wants to do anything with PDF files.
This includes reading or extracting text/tables from PDFs, combining or merging
multiple PDFs into one, splitting PDFs apart, rotating pages, adding watermarks,
creating new PDFs, filling PDF forms, encrypting/decrypting PDFs, extracting images,
and OCR on scanned PDFs to make them searchable. If the user mentions a .pdf file
or asks to produce one, use this skill."
```

**优点分析**：
- ✅ 枚举了几乎所有 PDF 相关场景
- ✅ "whenever the user wants to do **anything** with PDF"——推销式写法
- ✅ "If the user mentions a .pdf file"——包含间接触发条件
- ✅ 主体 < 300 行，高级功能指向 references/
- ✅ 附带 scripts/ 处理脆弱操作

#### 案例 2：frontend-design Skill

```yaml
description: "Create distinctive, production-grade frontend interfaces with high
design quality. Use this skill when the user asks to build web components, pages,
artifacts, posters, or applications (examples include websites, landing pages,
dashboards, React components, HTML/CSS layouts, or when styling/beautifying any
web UI). Generates creative, polished code and UI design that avoids generic
AI aesthetics."
```

**优点**：
- ✅ 大量列举触发场景（components, pages, artifacts, posters...）
- ✅ 区分了自身价值（"avoids generic AI aesthetics"）
- ✅ 主体指令清晰：先做 Design Thinking → 再编码

#### 案例 3：mcp-builder Skill

```yaml
description: "Guide for creating high-quality MCP (Model Context Protocol) servers
that enable LLMs to interact with external services through well-designed tools.
Use when building MCP servers to integrate external APIs or services, whether in
Python (FastMCP) or Node/TypeScript (MCP SDK)."
```

**优点**：
- ✅ 精确定义了适用场景
- ✅ 包含技术栈选择（Python / Node）
- ✅ 主体按 Phase 组织（Research → Implementation → Testing）

### 3.2 需要改进的 Description 对比

| 原始 | 问题 | 改进 |
|------|------|------|
| `A skill for code stuff` | 完全无法触发 | `Review code changes for security vulnerabilities, style violations, and best practice violations. Use when the user asks for code review, wants feedback on their code, or mentions PR review.` |
| `Helps with deployment` | 太模糊 | `Deploy applications to staging and production environments. Use when the user wants to deploy, push to production, release, or ship their code. Supports Docker, Kubernetes, and serverless deployments.` |
| `Data analysis toolkit` | 没有触发场景 | `Analyze datasets, create visualizations, and generate statistical reports. Use when the user mentions data analysis, wants charts or graphs, asks about correlations, or provides CSV/Excel files to analyze.` |

---

## 第四部分：Skills 生态全景

### 4.1 标准化进程

| 里程碑 | 时间 | 意义 |
|--------|------|------|
| Anthropic 发布 Agent Skills 规范 | 2025 Q3 | 开放标准诞生 |
| Claude Code 支持 Skills | 2025 Q4 | 首个主流产品落地 |
| Cursor / Codex 采纳 | 2026 Q1 | 跨平台生态形成 |
| agentskills.io 官网上线 | 2026 Q1 | 规范正式文档化 |
| Skills Marketplace 爆发 | 2026 Q2 | GitHub 28万+ Skills 收录 |

### 4.2 Skills vs 其他机制

| 维度 | Skills | CLAUDE.md / Rules | MCP Server | Plugin |
|------|--------|-------------------|------------|--------|
| 本质 | 纯 prompt + 资源 | 纯文本规则 | 外部工具接口 | 带代码的扩展 |
| 加载方式 | 按需加载 | 始终加载 | 按需调用 | 安装后常驻 |
| 上下文占用 | 极低（~100 tokens 闲置时） | 持续占用 | 仅调用时 | 持续占用 |
| 创建门槛 | 几分钟 | 低 | 中（需写服务器） | 高（需写代码） |
| 适用内容 | 流程/知识/模板 | 全局约定 | 外部 API/服务 | 新工具/事件 |
| 互操作 | 跨 Agent 复用 | 仅限特定 Agent | 跨 Agent 复用 | 平台特定 |

### 4.3 Skills 的局限性

1. **不解决一致性问题**——Skills 是"让 Agent 少犯错"的辅助手段，不是可靠性保证
2. **规范 vs 建议界限模糊**——部分"规范"在不同 Agent 实现中有不同解释
3. **Description 长度受限**——1024 字符要覆盖所有触发场景，有时不够
4. **没有版本管理机制**——多个 Skill 版本冲突时缺少协调

---

## 附录 A：YAML Frontmatter 字段速查

| 字段 | 必需 | 约束 | 说明 |
|------|------|------|------|
| `name` | ✅ | ≤64 字符，hyphen-case，与目录名一致 | 全局标识符 |
| `description` | ✅ | ≤1024 字符 | 触发核心：WHAT + WHEN + 关键词 |
| `license` | ❌ | — | 许可证声明 |
| `compatibility` | ❌ | ≤500 字符 | 环境依赖说明 |
| `metadata` | ❌ | 键值对 | 附加元数据 |
| `allowed-tools` | ❌ | 空格分隔 | 预批准工具列表（实验性） |
| `disable-model-invocation` | ❌ | true/false | 仅手动调用 |

## 附录 B：Description 优化检查清单

- [ ] 包含"做什么"（WHAT）
- [ ] 包含"什么时候用"（WHEN）
- [ ] 列举了 3+ 种用户可能的说法
- [ ] 包含文件格式关键词（如 .pdf, .docx）
- [ ] 包含同义词/近义词触发词
- [ ] 包含负面触发器（"不适用于 X"）
- [ ] 没有超过 1024 字符
- [ ] 用第三人称写
- [ ] 稍微"推销式"（因为 Agent 倾向欠触发）

## 附录 C：信息源列表

1. [agentskills.io/specification](https://agentskills.io/specification) — 官方规范
2. [anthropics/skills](https://github.com/anthropics/skills) — Anthropic 官方 Skills 仓库
3. [mgechev/skills-best-practices](https://github.com/mgechev/skills-best-practices) — 社区最佳实践
4. [skills-creator SKILL.md](./skill-creator-reference) — Anthropic 官方创建指南
5. [Agent Skills 规范全面解读 - wangjun.dev](https://www.wangjun.dev/2026/05/agent-skills-intuitively-and-exhaustively-explained/)
6. [Skills 从 0 到 1 完整创建教程 - cnblogs](https://www.cnblogs.com/qiniushanghai/p/20027864)
7. [Agent Skills 深度解析 - 掘金](https://juejin.cn/post/7600752623069036554)
8. [SKILL.md 如何编写才是真正有效的 - 知乎](https://zhuanlan.zhihu.com/p/2020578940163559437)
9. 实际 Skill 分析：pdf, pptx, docx, mcp-builder, webapp-testing, frontend-design, brand-guidelines, canvas-design
