#!/usr/bin/env bash
# Velero 备份与恢复脚本
# 用法：
#   bash velero-backup.sh backup   创建 taskboard 命名空间的备份
#   bash velero-backup.sh restore <备份名>  恢复备份到测试命名空间
# 前置条件：Velero 已安装并配置对象存储。
set -euo pipefail

ACTION="${1:?用法：bash velero-backup.sh backup|restore [备份名]}"

if [ "${ACTION}" = "backup" ]; then
  echo "== 创建备份 =="
  velero backup create taskboard-daily --include-namespaces taskboard --ttl 720h
  velero backup get
elif [ "${ACTION}" = "restore" ]; then
  BACKUP="${2:?恢复时需要指定备份名}"
  echo "== 恢复备份到测试命名空间 =="
  velero restore create taskboard-restore-test \
    --from-backup "${BACKUP}" --namespace-mappings taskboard:taskboard-restore
  velero restore get
else
  echo "未知操作：${ACTION}，用法：bash velero-backup.sh backup|restore [备份名]"
  exit 2
fi
