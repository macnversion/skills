#!/usr/bin/env python3
"""transform.py — 数据转换脚本

用途：读取 JSON 文件，执行简单转换（字段重命名、排序、过滤），输出到 stdout
用法：python3 transform.py --input <输入文件> [--rename <旧字段:新字段>] [--sort <字段>] [--filter <字段:值>]
示例：python3 transform.py --input data.json --rename name:title --sort date --filter status:active

仅使用 Python 标准库。
"""

import argparse
import json
import sys
from typing import Any


def load_json(filepath: str) -> Any:
    """从文件路径加载 JSON 数据。

    Args:
        filepath: JSON 文件路径

    Returns:
        解析后的 Python 对象

    Raises:
        SystemExit: 文件读取或解析失败时退出
    """
    try:
        with open(filepath, "r", encoding="utf-8") as f:
            return json.load(f)
    except FileNotFoundError:
        print(f"错误：文件不存在：{filepath}", file=sys.stderr)
        sys.exit(1)
    except json.JSONDecodeError as e:
        print(f"错误：JSON 解析失败：{e}", file=sys.stderr)
        sys.exit(1)


def rename_fields(data: Any, rename_map: dict[str, str]) -> Any:
    """对字典中的字段进行重命名。

    Args:
        data: 输入数据（字典或列表）
        rename_map: 旧字段名到新字段名的映射

    Returns:
        重命名后的数据
    """
    if isinstance(data, list):
        return [rename_fields(item, rename_map) for item in data]
    elif isinstance(data, dict):
        result = {}
        for key, value in data.items():
            new_key = rename_map.get(key, key)
            result[new_key] = rename_fields(value, rename_map)
        return result
    return data


def sort_data(data: list[dict], sort_key: str) -> list[dict]:
    """对列表中的字典按指定字段排序。

    Args:
        data: 字典列表
        sort_key: 排序字段名

    Returns:
        排序后的列表
    """
    if not isinstance(data, list):
        return data
    try:
        return sorted(data, key=lambda x: x.get(sort_key, ""))
    except TypeError:
        # 字段值类型不一致时，转为字符串排序
        return sorted(data, key=lambda x: str(x.get(sort_key, "")))


def filter_data(data: list[dict], field: str, value: str) -> list[dict]:
    """按字段值过滤列表中的字典。

    Args:
        data: 字典列表
        field: 过滤字段名
        value: 期望的字段值（字符串匹配）

    Returns:
        过滤后的列表
    """
    if not isinstance(data, list):
        return data
    return [item for item in data if str(item.get(field, "")) == value]


def parse_rename_arg(rename_list: list[str] | None) -> dict[str, str]:
    """解析重命名参数列表。

    Args:
        rename_list: 形如 ["old:new", "a:b"] 的列表

    Returns:
        旧名到新名的映射字典
    """
    result: dict[str, str] = {}
    if not rename_list:
        return result
    for item in rename_list:
        if ":" not in item:
            print(f"警告：跳过无效的重命名参数：{item}（格式应为 旧字段:新字段）", file=sys.stderr)
            continue
        old, new = item.split(":", 1)
        result[old] = new
    return result


def parse_filter_arg(filter_str: str | None) -> tuple[str, str] | None:
    """解析过滤参数。

    Args:
        filter_str: 形如 "field:value" 的字符串

    Returns:
        (字段名, 值) 元组，或 None
    """
    if not filter_str:
        return None
    if ":" not in filter_str:
        print(f"警告：跳过无效的过滤参数：{filter_str}（格式应为 字段:值）", file=sys.stderr)
        return None
    field, value = filter_str.split(":", 1)
    return (field, value)


def main() -> None:
    """主函数：解析参数、执行转换、输出结果。"""
    parser = argparse.ArgumentParser(
        description="读取 JSON 文件，执行字段重命名、排序、过滤，输出到 stdout"
    )
    parser.add_argument(
        "--input", required=True, help="输入 JSON 文件路径"
    )
    parser.add_argument(
        "--rename", action="append", help="字段重命名（格式：旧字段:新字段），可多次使用"
    )
    parser.add_argument(
        "--sort", help="按指定字段排序（仅对列表有效）"
    )
    parser.add_argument(
        "--filter", dest="filter_arg", help="过滤条件（格式：字段:值，仅对列表有效）"
    )

    args = parser.parse_args()

    # 加载数据
    data = load_json(args.input)

    # 字段重命名
    rename_map = parse_rename_arg(args.rename)
    if rename_map:
        data = rename_fields(data, rename_map)

    # 排序
    if args.sort:
        if isinstance(data, list):
            data = sort_data(data, args.sort)
        else:
            print("警告：--sort 仅对列表类型数据有效，已跳过", file=sys.stderr)

    # 过滤
    filter_result = parse_filter_arg(args.filter_arg)
    if filter_result:
        field, value = filter_result
        if isinstance(data, list):
            data = filter_data(data, field, value)
        else:
            print("警告：--filter 仅对列表类型数据有效，已跳过", file=sys.stderr)

    # 输出
    print(json.dumps(data, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
