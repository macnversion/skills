# docx · 速查表

## 基本信息
- **用途一句话**：创建、读取、编辑、分析 Word（.docx）文档，支持目录、页码、页眉、表格、修订、批注。
- **类别**：文档
- **安装平台**：Claude Code ✅ | OpenCode ✅ | Codex ☐ | ZCode ✅
- **源文件**：[`../../skills/docx/SKILL.md`](../../skills/docx/SKILL.md)
- **是否在 inventory 中登记**：✅

## 什么时候用（触发场景）
- 用户提到 "Word 文档"、"word doc"、".docx"、"报告/备忘录/信函/模板" 且要 Word 交付时
- 需要给文档加目录、标题层级、页码、页眉、字母头时
- 要从 .docx 提取/重组内容、插换图片、查找替换、处理修订/批注时

> **不要用于**：PDF（用 pdf skill）、电子表格（用 xlsx）、Google Docs、与文档无关的通用编码。

## 怎么用（关键命令 / 调用）

核心思路：.docx 本质是装 XML 的 ZIP。

| 任务 | 做法 |
|------|------|
| 读取/分析内容 | `pandoc` 或解包取原始 XML |
| 新建文档 | 用 `docx-js`（见 SKILL.md "Creating New Documents"） |
| 编辑已有文档 | 解包 → 改 XML → 重新打包 |

```bash
# .doc → .docx 转换（旧文件必做）
python skills/docx/scripts/office/soffice.py --headless --convert-to docx document.doc

# 读取内容（含修订痕迹）
pandoc --track-changes=all document.docx -o output.md

# 取原始 XML
python skills/docx/scripts/office/unpack.py document.docx unpacked/

# 转 PDF 再转图片（用于视觉检查）
python skills/docx/scripts/office/soffice.py --headless --convert-to pdf document.docx
pdftoppm -jpeg -r 150 document.pdf page
```

- **触发关键词**：Word 文档、docx、报告、备忘录、letterhead、修订、批注
- **可用脚本**（`scripts/` 下）：`accept_changes.py`（接受修订）、`comment.py`（批注）、`office/`（unpack/pack/soffice）、`templates/`

## 典型流程
1. **判断类型**：新建还是改已有？是 .doc 先转 .docx。
2. **新建路径**：docx-js 组装段落/表格/样式 → 保存。
3. **编辑路径**：unpack → 改 XML → pack 回 .docx。
4. **验证**：转 PDF/图片肉眼检查格式。

## ⚠️ 坑 / 注意事项
- 旧版 `.doc` **必须先转 .docx** 才能编辑，否则 XML 结构不对。
- 编辑已有文档要走 unpack/pack，**不要**整文件重写，否则丢格式。
- `--track-changes=all` 才能看到修订；默认会忽略。
- 跨平台一致：三平台装的 docx 是同一份代码，行为一致。

## 相关
- 关联 skill：`pdf`（PDF 处理）、`doc-coauthoring`（文档协作流程）
- 参考快照：[`../snapshots/claude-code.md`](../snapshots/claude-code.md) · [`../snapshots/opencode.md`](../snapshots/opencode.md) · [`../snapshots/zcode.md`](../snapshots/zcode.md)
