#!/usr/bin/env bash
# 对象存储跨区域复制比对脚本：列出主备两个桶的对象清单，输出缺失的对象名。
# 用途：故障切换之后核对备用区域的桶里缺了哪些对象，再从主区域重新复制。
# 用法：PRIMARY_BUCKET=taskboard-attachments-hk STANDBY_BUCKET=taskboard-attachments-sg ./sync-objects.sh
# 依赖：aws CLI 已配置，两个桶的读取权限已开通。
set -euo pipefail

PRIMARY_BUCKET="${PRIMARY_BUCKET:?请设置主区域桶名}"
STANDBY_BUCKET="${STANDBY_BUCKET:?请设置备用区域桶名}"

tmpdir="$(mktemp -d)"
trap 'rm -rf "$tmpdir"' EXIT

echo "列出主区域桶对象清单：$PRIMARY_BUCKET"
aws s3api list-objects-v2 --bucket "$PRIMARY_BUCKET" --query 'Contents[].Key' --output text | tr '\t' '\n' | sort > "$tmpdir/primary.txt"

echo "列出备用区域桶对象清单：$STANDBY_BUCKET"
aws s3api list-objects-v2 --bucket "$STANDBY_BUCKET" --query 'Contents[].Key' --output text | tr '\t' '\n' | sort > "$tmpdir/standby.txt"

echo "主区域对象数：$(wc -l < "$tmpdir/primary.txt")"
echo "备用区域对象数：$(wc -l < "$tmpdir/standby.txt")"
echo "备用区域缺失的对象："
comm -23 "$tmpdir/primary.txt" "$tmpdir/standby.txt" | tee "$tmpdir/missing.txt"
echo "缺失对象数：$(wc -l < "$tmpdir/missing.txt")"
echo "缺失清单已保存到 $tmpdir/missing.txt，重新复制时按清单逐个执行 aws s3 cp。"
