# 系统架构设计：Good Skill Practice + Skill Template

---

## Part A：系统设计

### 1. 实现方法

#### 核心技术挑战

| 挑战 | 说明 | 应对策略 |
|------|------|----------|
| 指南与模板的单一信源 | 指南引用模板文件作为示例，两处内容需保持一致 | 指南中只引用模板的**相对路径**，不内嵌内容；模板自身带完整注释 |
| 模板的通用性 vs 示例具体性 | 模板需足够通用（占位符），但示例又需足够具体让人理解 | SKILL.md 主体用占位符 + 写法注释；scripts/ 和 references/ 用具体可运行的示例，注释标明"可替换" |
| 渐进式加载理念的自我演示 | 指南本身就应践行"瘦上下文"原则 | 指南控制在合理篇幅，详细案例和生态全景放在附录或引用 |

#### 技术选型

本项目**无代码框架依赖**——交付物为纯文档 + 示例脚本，不涉及前端/后端框架。

| 组件 | 选型 | 理由 |
|------|------|------|
| 指南文档 | Markdown | 无需编译，直接渲染，与 Skills 生态一致 |
| SKILL.md 模板 | Markdown + YAML frontmatter | 符合 Agent Skills 规范 |
| 示例脚本 (Bash) | Bash 5+ | 零依赖，适合文件操作/校验等场景 |
| 示例脚本 (Python) | Python 3.10+，仅标准库 | 示例脚本应自包含，不引入 pip 依赖 |
| 示例资源 | JSON | 通用结构化格式，无需解释器 |
| 骨架生成脚本 (P2) | Bash | 交互式 CLI，零依赖 |

#### 架构模式

不适用 MVC/MVVM。采用**文档驱动的分层结构**：

```
指南层（知识）──引用──▶ 模板层（实践）
                          │
                          ├── SKILL.md（核心指令）
                          ├── scripts/（确定性操作）
                          ├── references/（补充上下文）
                          └── assets/（资源模板）
```

---

### 2. 文件列表

所有路径相对于 `/Users/machuan/CodeSpace/skills/docker/`：

```
docker/
├── ARCHITECTURE.md                          # 本文件：架构设计 + 任务分解
├── PRD.md                                   # 已有：产品需求文档
│
├── guide/
│   └── good-skill-practice.md               # P0#1：Good Skill Practice 指南文档
│                                            #   涵盖五维模型、Description 写法、
│                                            #   渐进式加载、步骤化指令、脚本兜底、
│                                            #   反模式、检查清单
│                                            #   P1#7：实战案例对比（2-3 个好 vs 差）
│                                            #   P1#9：何时拆分 Skill
│                                            #   P2#12：Skills 生态全景（附录）
│
└── skill-template/                          # P0#2：Skill Template 完整目录结构
    ├── README.md                            # P1#8：一页式说明
    ├── SKILL.md                             # P0#3：SKILL.md 模板（含占位符+注释）
    ├── scripts/                             # P0#4：示例脚本目录
    │   ├── validate.sh                      # Bash 示例：文件校验脚本
    │   └── transform.py                     # Python 示例：数据转换脚本
    ├── references/                          # P0#5：示例参考文档目录
    │   └── REFERENCE.md                     # 示例：从 SKILL.md 外移的详细参考
    └── assets/                              # P0#6：示例资源目录
        ├── output-template.json             # P0#6：输出模板示例
        └── skill-quality-scorecard.md       # P2#10：五维评价打分表
```

**文件总数**：9 个（不含已有 PRD.md 和本 ARCHITECTURE.md）

**P2 交付物说明**：
- `skill-quality-scorecard.md`（P2#10）放入 `assets/`，因为它是评价工具/资源
- `create-skill.sh`（P2#11）应放入 `scripts/`，但考虑到它是**模板自身的工具**而非示例脚本，暂不纳入模板内部，建议作为独立脚本放在 `docker/` 根目录下（但本次不实现）
- Skills 生态全景（P2#12）作为指南附录

---

### 3. 数据结构与接口

文件间的引用关系用 classDiagram 表示：

```mermaid
classDiagram
    class GuideDoc {
        +文件: guide/good-skill-practice.md
        +内容: 五维模型 + Description写法 + 渐进式加载
        +内容: 步骤化指令 + 脚本兜底 + 反模式 + 检查清单
        +内容: P1: 实战案例 + 何时拆分
        +内容: P2: 生态全景(附录)
        +引用: SKILL.md 相对路径
        +引用: scripts/ 相对路径
        +引用: references/ 相对路径
        +引用: assets/ 相对路径
    }

    class TemplateReadme {
        +文件: skill-template/README.md
        +内容: 模板说明 + 使用方法 + 目录速查
        +引用: SKILL.md
        +引用: scripts/
        +引用: references/
        +引用: assets/
    }

    class SKILL_md {
        +文件: skill-template/SKILL.md
        +内容: YAML frontmatter + 概述 + 快速参考
        +内容: 步骤化指令 + 常见陷阱 + 示例
        +特征: 每段含占位符 + 写法注释
        +引用: scripts/validate.sh
        +引用: scripts/transform.py
        +引用: references/REFERENCE.md
        +引用: assets/output-template.json
    }

    class ValidateSH {
        +文件: skill-template/scripts/validate.sh
        +语言: Bash
        +功能: 文件存在性+格式校验
        +特征: 自包含、描述性错误信息
        +输入: 目标文件路径
        +输出: 校验结果(0=通过, 1=失败)
    }

    class TransformPY {
        +文件: skill-template/scripts/transform.py
        +语言: Python 3 (仅标准库)
        +功能: JSON 数据转换示例
        +特征: 自包含、argparse CLI、描述性错误
        +输入: JSON 文件路径 + 可选参数
        +输出: 转换后的 JSON 到 stdout
    }

    class ReferenceMD {
        +文件: skill-template/references/REFERENCE.md
        +内容: 从 SKILL.md 外移的详细参考
        +特征: 展示渐进式加载中第3层内容组织
        +引用: assets/output-template.json
    }

    class OutputTemplateJSON {
        +文件: skill-template/assets/output-template.json
        +内容: 输出模板示例(带注释)
        +特征: 展示 assets/ 的用途
    }

    class QualityScorecard {
        +文件: skill-template/assets/skill-quality-scorecard.md
        +内容: 五维评价打分表 (P2)
        +关联: 对应指南中五维模型
    }

    GuideDoc --> SKILL_md : 引用路径示例
    GuideDoc --> ValidateSH : 引用脚本示例
    GuideDoc --> ReferenceMD : 引用外移示例
    GuideDoc --> QualityScorecard : 引用打分工具
    TemplateReadme --> SKILL_md : 说明用途
    TemplateReadme --> ValidateSH : 说明用途
    TemplateReadme --> TransformPY : 说明用途
    TemplateReadme --> ReferenceMD : 说明用途
    TemplateReadme --> OutputTemplateJSON : 说明用途
    SKILL_md --> ValidateSH : 步骤中调用
    SKILL_md --> TransformPY : 步骤中调用
    SKILL_md --> ReferenceMD : "详见"链接
    SKILL_md --> OutputTemplateJSON : 输出格式引用
    ReferenceMD --> OutputTemplateJSON : 模板引用
    QualityScorecard --> GuideDoc : 对应五维模型
```

#### 关键接口约定

| 接口 | 方向 | 约定 |
|------|------|------|
| 指南 → 模板文件 | 引用 | 使用**相对路径**，如 `skill-template/SKILL.md`、`skill-template/scripts/validate.sh` |
| SKILL.md → scripts/ | 调用 | 步骤中写明 `bash scripts/validate.sh <file>` 或 `python scripts/transform.py <file>` |
| SKILL.md → references/ | 链接 | Markdown 相对链接 `[详细参考](references/REFERENCE.md)` |
| SKILL.md → assets/ | 引用 | 步骤中写明"参考 `assets/output-template.json` 的格式" |
| scripts → stdout/stderr | 输出 | 成功输出到 stdout，错误输出到 stderr，退出码 0=成功 1=失败 |
| references/ → assets/ | 引用 | Markdown 相对链接 |

---

### 4. 程序调用流程

以"用户使用模板创建 Skill 并验证"为例：

```mermaid
sequenceDiagram
    actor User as 开发者
    participant Guide as guide/good-skill-practice.md
    participant Readme as skill-template/README.md
    participant SKILL as skill-template/SKILL.md
    participant Script as scripts/validate.sh
    participant Ref as references/REFERENCE.md
    participant Asset as assets/output-template.json

    User->>Guide: 1. 阅读指南，学习 Skill 写法
    Guide-->>User: 五维模型 + Description 公式 + 反模式 + 检查清单
    Guide-->>User: 引用模板路径：skill-template/

    User->>Readme: 2. 打开模板 README，了解目录结构
    Readme-->>User: 每个目录/文件的用途速查

    User->>SKILL: 3. 复制 SKILL.md，替换占位符
    SKILL-->>User: YAML frontmatter + 步骤模板 + 陷阱模板

    User->>Ref: 4. 查看 REFERENCE.md，理解外移写法
    Ref-->>User: 详细内容组织示例 + 链接到 assets/

    User->>Asset: 5. 查看 output-template.json，理解资源存放
    Asset-->>User: JSON 模板结构 + 字段注释

    User->>Script: 6. 运行 validate.sh 验证自己的 Skill 文件
    Script-->>User: 校验结果 (0=通过 / 1=失败)

    User->>Guide: 7. 用检查清单自评 Description
    Guide-->>User: Description 优化检查清单 (9 项)

    User->>Guide: 8. (P2) 用打分表量化评估
    Guide-->>User: 引用 assets/skill-quality-scorecard.md
```

---

### 5. 不明确之处

| # | 问题 | 假设/处理方式 |
|---|------|--------------|
| 1 | `create-skill.sh`（P2#11）是放在模板内还是模板外？ | 放在 `docker/` 根目录下，不在 `skill-template/scripts/` 内——因为它是**创建模板的工具**，不是模板内部的示例脚本。本次 P2 可选实现。 |
| 2 | 指南是否需要独立目录 `guide/`，还是直接放根目录 `good-skill-practice.md`？ | 使用 `guide/` 子目录——为将来可能添加其他指南（如进阶篇）预留空间，且与 `skill-template/` 平级，结构清晰。 |
| 3 | Python 示例脚本是否可引入 pip 依赖？ | 否。示例脚本必须仅用标准库，确保 `python3 transform.py` 开箱即用，无需 pip install。 |
| 4 | SKILL.md 模板的 name 字段填什么？ | 填 `your-skill-name`（占位符）+ 注释说明替换规则：必须与目录名一致、hyphen-case、≤64 字符。 |
| 5 | 指南中引用模板路径时，基准路径是什么？ | 以 `docker/` 为基准，如 `skill-template/SKILL.md`。用户实际使用时需调整为自己的路径。 |

---

## Part B：任务分解

### 6. 所需包

本项目无外部依赖。环境要求：

```
- Bash 5+: 运行 validate.sh
- Python 3.10+: 运行 transform.py（仅标准库）
- Markdown 渲染器: 阅读 .md 文件（GitHub / VS Code / 任意 Markdown 预览）
```

### 7. 任务列表（按依赖顺序）

---

#### T01: 项目基础设施 + Skill Template 骨架

**任务说明**：创建目录结构、README.md 和 SKILL.md 模板——这是整个项目的骨架和入口。

**源文件**：
- `skill-template/README.md`
- `skill-template/SKILL.md`

**依赖**：无

**优先级**：P0

**详细要求**：
1. 创建 `skill-template/`、`skill-template/scripts/`、`skill-template/references/`、`skill-template/assets/` 目录
2. `README.md`：一页式说明（模板是什么、怎么用、目录速查表），每个目录/文件用一句话描述用途
3. `SKILL.md`：完整的标准模板，包含以下段落（每段有占位符 + 写法注释）：
   - YAML frontmatter（name: `your-skill-name` + 注释、description 占位符、allowed-tools 占位符）
   - 概述（2-3 句话占位符）
   - 快速参考（表格模板）
   - 步骤化指令（3-5 步模板，含决策树占位符）
   - 常见陷阱（3-5 条模板，每条含"为什么"说明）
   - 示例（输入/输出模板）
   - 外移引用（链接到 references/ 和 assets/）
4. SKILL.md 总行数 < 500 行

---

#### T02: 示例脚本 + 示例参考文档 + 示例资源

**任务说明**：填充模板中的示例内容，确保脚本可运行、文档有实质内容、资源有真实结构。

**源文件**：
- `skill-template/scripts/validate.sh`
- `skill-template/scripts/transform.py`
- `skill-template/references/REFERENCE.md`
- `skill-template/assets/output-template.json`

**依赖**：T01（目录结构需已创建）

**优先级**：P0

**详细要求**：
1. `validate.sh`：
   - 功能：校验目标文件是否存在、是否为空、扩展名是否匹配
   - 接受一个文件路径参数
   - 输出校验结果到 stdout，错误到 stderr
   - 退出码：0=通过，1=失败
   - 文件头部有注释说明用途、用法、输入输出
   - 可直接 `bash validate.sh some-file.ext` 运行
2. `transform.py`：
   - 功能：读取 JSON，做简单转换（如字段重命名、排序、过滤），输出到 stdout
   - 使用 argparse，接受 `--input` 和可选 `--sort-key` 参数
   - 仅用标准库（json, argparse, sys）
   - 文件头部有 docstring 说明用途、用法、输入输出
   - 可直接 `python3 transform.py --input file.json` 运行
3. `REFERENCE.md`：
   - 展示从 SKILL.md 外移的详细参考内容如何组织
   - 包含：标题、概述、详细步骤/参数说明、注意事项
   - 内部引用 `assets/output-template.json` 作为模板示例
4. `output-template.json`：
   - 一个有意义的 JSON 模板（如数据报告输出格式）
   - 包含 `_comment` 字段或 JSON 内注释说明每个字段的用途
   - 展示 assets/ 目录的典型用途

---

#### T03: Good Skill Practice 指南文档

**任务说明**：撰写核心指南，涵盖 P0 全部知识内容 + P1 实战案例和拆分标准 + P2 生态全景。

**源文件**：
- `guide/good-skill-practice.md`

**依赖**：T01 + T02（指南需要引用模板中的具体文件路径作为示例）

**优先级**：P0（核心交付物）

**详细要求**：
1. 文档结构（按以下顺序组织）：
   - TL;DR（3 句话总结：准触发 + 精指令 + 瘦上下文）
   - 五维评价模型（表格：维度/权重/好的标准/差的标准）
   - Description 写法：推销式 + 负面触发器（公式 + 正反例）
   - 渐进式三层加载（架构图 + 行数/token 预算）
   - 步骤化指令写法（vs 散文对比 + 模板）
   - 脆弱操作用脚本兜底（原则 + 引用 `skill-template/scripts/`）
   - 常见反模式（6 个反模式表格：隐形/臃肿/散文/万能/手册/孤立）
   - Description 优化检查清单（9 项 checkbox）
   - **[P1]** 实战案例对比（2-3 个好 vs 差 Description + 1 个好 vs 差 Skill 结构）
   - **[P1]** 何时拆分 Skill（4 条判断标准 + 决策流程图）
   - **[P2]** Skills 生态全景（附录：Skills vs Rules/MCP/Plugin 对比表 + 标准化进程）
2. 引用模板时使用相对路径：`skill-template/SKILL.md`、`skill-template/scripts/validate.sh` 等
3. 不内嵌模板内容，保持单一信源
4. 中文撰写

---

#### T04: P2 扩展内容（打分表 + 骨架生成脚本）

**任务说明**：实现 P2 锦上添花需求——五维打分表和骨架生成脚本。

**源文件**：
- `skill-template/assets/skill-quality-scorecard.md`
- `create-skill.sh`（放在 `docker/` 根目录）

**依赖**：T01（打分表需要对应五维模型；骨架脚本需要参考模板结构）

**优先级**：P2

**详细要求**：
1. `skill-quality-scorecard.md`：
   - 对应五维评价模型的量化打分工具
   - 每个维度列出 3-5 个评分项，1-5 分制
   - 含总分计算规则和等级划分（优秀/良好/及格/不合格）
   - 可直接打印或复制使用
2. `create-skill.sh`：
   - 交互式 Bash 脚本
   - 提示用户输入：Skill 名称、描述、需要的目录（scripts/references/assets 多选）
   - 自动创建目录结构 + 生成 SKILL.md 骨架（从模板复制并替换占位符）
   - 零外部依赖，纯 Bash + 基础命令（mkdir, cp, sed/read）

---

### 8. 共享知识

```
- 语言：所有文档和注释使用中文，脚本内注释也用中文，代码标识符用英文
- 编码：所有 .md 和 .py 文件使用 UTF-8 编码
- 换行符：使用 LF（Unix 风格），脚本必须兼容 Linux/macOS
- 路径分隔符：统一使用正斜杠 / ，不使用反斜杠 \
- 引用约定：指南引用模板使用相对路径（以 docker/ 为基准）
- SKILL.md name 字段：占位符 your-skill-name + 注释说明替换规则（hyphen-case, ≤64 字符, 与目录名一致）
- Python 脚本：仅使用标准库，不引入 pip 依赖，确保 python3 直接运行
- Bash 脚本：使用 #!/usr/bin/env bash shebang，set -euo pipefail
- 行数约束：SKILL.md < 500 行；references/ 单文件无硬限制
- 目录深度：references/ 保持一层深度（不嵌套子目录）
- Markdown 风格：ATX 标题（# 风格），代码块指定语言
- YAML frontmatter：name 和 description 为必填字段
- 脚本退出码：0=成功，1=失败，错误信息输出到 stderr
```

### 9. 任务依赖图

```mermaid
graph TD
    T01["T01: 项目基础设施 + Skill Template 骨架<br/>(README.md, SKILL.md)<br/>P0"]
    T02["T02: 示例脚本 + 参考文档 + 资源<br/>(validate.sh, transform.py,<br/>REFERENCE.md, output-template.json)<br/>P0"]
    T03["T03: Good Skill Practice 指南<br/>(good-skill-practice.md)<br/>P0"]
    T04["T04: P2 扩展内容<br/>(scorecard, create-skill.sh)<br/>P2"]

    T01 --> T02
    T01 --> T03
    T02 --> T03
    T01 --> T04
```

**关键路径**：T01 → T02 → T03（P0 核心交付物链路）

**并行机会**：T02 和 T04 可并行（T04 仅依赖 T01 的目录结构），但 T04 是 P2 优先级，建议先集中完成 T01→T02→T03。
