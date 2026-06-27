# Skill Template

一个开箱即用的 Skill 模板，帮助你快速创建符合最佳实践的 Agent Skill。

## 这是什么？

这是 [Good Skill Practice 指南](../guide/good-skill-practice.md) 的配套模板。包含标准目录结构、SKILL.md 骨架、示例脚本和参考文档，让你写新 Skill 时只需填空，无需从零开始。

## 怎么用？

### 方式一：交互式脚本（推荐）

```bash
bash ../create-skill.sh
```

按提示输入 Skill 名称、描述、所需目录，脚本会自动生成完整结构。

### 方式二：手动复制

1. 复制整个 `skill-template/` 目录，重命名为你的 Skill 名称
2. 编辑 `SKILL.md`，按注释填入实际内容
3. 按需保留 `scripts/`、`references/`、`assets/` 目录
4. 删除不需要的示例文件

## 目录速查表

| 路径 | 用途 | 是否必需 |
|------|------|----------|
| `SKILL.md` | 元数据 + 核心指令（< 500 行） | ✅ 必需 |
| `scripts/` | 确定性脚本（脆弱操作兜底） | 可选 |
| `scripts/validate.sh` | 示例：文件校验脚本 | 示例 |
| `scripts/transform.py` | 示例：数据转换脚本 | 示例 |
| `references/` | 补充上下文文档 | 可选 |
| `references/REFERENCE.md` | 示例：参考文档 | 示例 |
| `assets/` | 输出模板、配置等资源 | 可选 |
| `assets/output-template.json` | 示例：输出格式模板 | 示例 |
| `assets/skill-quality-scorecard.md` | 五维评价打分工具 | 工具 |

## 核心原则

- **Description 决定生死**：写不好 = 隐形 Skill
- **步骤化 > 散文**：编号步骤 + 决策树
- **< 500 行**：详情外移到 `references/`
- **脆弱操作用脚本**：不要让 AI 从零写确定性代码

## 延伸阅读

- [Good Skill Practice 指南](../guide/good-skill-practice.md) — 完整的最佳实践文档
- [Skills 深度调研报告](../deliverables/skills-deep-research-report.md) — 调研素材
