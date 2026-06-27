# PRD：Good Skill Practice + Skill Template

## 项目信息

- **Language**: 中文
- **Project Name**: `docker`（skills/docker/）
- **原始需求**：在 `/Users/machuan/CodeSpace/skills/docker/` 下交付两个核心产物——(1) 如何写出好 Skill 的实践指南文档；(2) 一个可直接复制使用的 Skill 模板，包含 SKILL.md、scripts/、references/、assets/ 等目录的示例与说明。

## 产品定义

### Product Goals

1. **降低 Skill 创作门槛**：开发者/产品经理拿到模板后 10 分钟内能创建出自己的 Skill 骨架，无需从零摸索目录结构和文件规范。
2. **提升 Skill 质量**：通过实践指南传授"准触发 + 精指令 + 瘦上下文"的核心方法论，让用户写出的 Skill 触发率 > 80%、指令可靠、上下文高效。
3. **建立可复用的知识资产**：指南和模板不是一次性文档，而是可随 Skills 生态演进而持续迭代的基础设施。

### User Stories

1. **As a** 新手开发者, **I want** 一份结构清晰的 Skill 模板（含每个目录/文件的用途注释）, **so that** 我能直接复制并快速填入自己的内容，不用猜测文件该放哪。
2. **As a** 产品经理, **I want** 一份"好 Skill 实践指南"提炼关键规则和反模式, **so that** 我能判断自己写的 Skill 是否合格，避免犯常见错误。
3. **As a** 开发者, **I want** 模板中 scripts/ 目录下有真实可运行的示例脚本, **so that** 我理解"脆弱操作用脚本兜底"到底是什么意思、脚本该怎么写。
4. **As a** 开发者, **I want** 模板中 references/ 目录下有示例参考文档, **so that** 我理解"渐进式加载"中详情外移的具体做法。
5. **As a** 已有 Skill 的维护者, **I want** 指南中有"Description 优化检查清单", **so that** 我能系统性地诊断和改进已有 Skill 的触发问题。

## 需求池

### P0：Must Have

| # | 需求 | 说明 |
|---|------|------|
| 1 | **Good Skill Practice 指南文档** | 核心交付物之一。涵盖：好 Skill 五维评价模型、Description 写法（推销式 + 负面触发器）、渐进式三层加载、步骤化指令写法、脆弱操作用脚本兜底、常见反模式、Description 优化检查清单 |
| 2 | **Skill Template 完整目录结构** | `SKILL.md` + `scripts/` + `references/` + `assets/`，每个目录下至少有一个带注释的示例文件 |
| 3 | **SKILL.md 模板** | 包含 YAML frontmatter（name/description/allowed-tools）、概述、快速参考、步骤化指令、常见陷阱、示例等标准段落，每段都有占位符和写法注释 |
| 4 | **scripts/ 示例脚本** | 至少 1 个可运行的示例脚本（如 validate.sh），带注释说明脚本的用途、输入输出、错误处理方式 |
| 5 | **references/ 示例文档** | 至少 1 个示例参考文档（如 REFERENCE.md），展示从 SKILL.md 外移的详细内容如何组织 |
| 6 | **assets/ 示例资源** | 至少 1 个示例资源文件（如 template.json），展示输出模板/Schema 的存放方式 |

### P1：Should Have

| # | 需求 | 说明 |
|---|------|------|
| 7 | **指南中的实战案例对比** | 包含 2-3 个"好 vs 差"Description 对比、好 Skill vs 差 Skill 的结构对比，让用户有直观感知 |
| 8 | **模板根目录 README.md** | 一页式说明：这个模板是什么、怎么用、每个目录/文件的用途速查 |
| 9 | **指南中的"何时拆分 Skill"判断标准** | 帮助用户判断一个 Skill 是否应该拆分为多个 |

### P2：Nice to Have

| # | 需求 | 说明 |
|---|------|------|
| 10 | **assets/ 下放一个 Skill 质量自评打分表** | 对应五维评价模型的打分工具，用户可用来量化评估自己的 Skill |
| 11 | **scripts/ 下放一个 Skill 骨架生成脚本** | `create-skill.sh`，交互式生成一个新的 Skill 目录结构 |
| 12 | **指南中补充 Skills 生态全景** | Skills vs Rules/MCP/Plugin 对比、标准化进程等宏观视角（调研报告已有素材） |

## 待确认问题

1. **模板的领域选型**：当前模板应该是一个"通用 Skill 模板"还是选一个具体领域（如 PDF 处理）作为载体？通用模板抽象但覆盖面广，具体领域更直观但可能误导用户认为模板只适用于该领域。**建议：通用模板，用占位符而非具体业务逻辑。**
2. **脚本语言选择**：scripts/ 示例脚本用 Bash 还是 Python？Bash 门槛更低但功能有限，Python 更通用但增加依赖。**建议：提供一个 Bash 示例 + 一个 Python 示例，覆盖两种模式。**
3. **指南和模板的文档关系**：指南中是否需要反复引用模板中的具体文件作为示例？还是两者保持独立？**建议：指南引用模板路径（如 `详见 docker/skill-template/SKILL.md`），但不内嵌内容，保持单一信源。**
4. **SKILL.md 的 name 字段**：模板的 name 应该填什么？真实名称（如 `skill-template`）还是占位符（如 `your-skill-name`）？**建议：用占位符 + 注释说明替换规则。**
