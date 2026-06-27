# 参考文档示例

> 本文档演示如何组织外移到 `references/` 的补充内容。
> 当 SKILL.md 正文过长（> 500 行）时，将详细步骤、参数说明等内容移至此处。

## 概述

本文档是 `[your-skill-name]` Skill 的补充参考，包含 SKILL.md 中无法详述的：

- 详细参数说明
- 高级操作步骤
- 边缘情况处理

SKILL.md 只保留核心指令和快速参考，深度内容按需从本文件加载。

## 详细参数说明

### transform.py 参数

| 参数 | 必需 | 默认值 | 说明 |
|------|------|--------|------|
| `--input` | ✅ | — | 输入 JSON 文件路径 |
| `--rename` | ❌ | 无 | 字段重命名，格式：`旧字段:新字段`，可多次使用 |
| `--sort` | ❌ | 无 | 按指定字段排序，仅对列表类型数据有效 |
| `--filter` | ❌ | 无 | 过滤条件，格式：`字段:值`，仅对列表类型数据有效 |

### validate.sh 参数

| 参数 | 位置 | 必需 | 说明 |
|------|------|------|------|
| 文件路径 | 第 1 个 | ✅ | 要校验的文件路径 |
| 预期扩展名 | 第 2 个 | ❌ | 期望的文件扩展名（不含点号），如 `json`、`csv` |

## 高级用法

### 多步转换管道

可以链式调用脚本完成复杂转换：

```bash
# 步骤 1：过滤活跃记录
python3 scripts/transform.py --input data.json --filter status:active > active.json

# 步骤 2：重命名字段 + 排序
python3 scripts/transform.py --input active.json --rename name:title --sort date > result.json

# 步骤 3：校验输出文件
bash scripts/validate.sh result.json json
```

### 与输出模板配合

转换完成后，可参照 [assets/output-template.json](../assets/output-template.json) 检查输出格式是否符合预期。

## 注意事项

1. **编码**：所有文件使用 UTF-8 编码，`transform.py` 通过 `ensure_ascii=False` 保留非 ASCII 字符
2. **排序稳定性**：`--sort` 使用 Python 的稳定排序，相同键值的元素保持原始顺序
3. **过滤是精确匹配**：`--filter` 对值做字符串精确匹配，不支持通配符或正则
4. **重命名是全局的**：`--rename` 会递归应用到所有嵌套层级中的同名字段
