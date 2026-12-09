#!/usr/bin/env bash
# etcd 备份脚本：在控制面节点上执行，备份文件保存到 /backup 目录。
# 用法：bash etcd-backup.sh
# 备份文件应当复制到集群之外的位置，备份后验证快照状态。
set -euo pipefail

BACKUP_DIR="/backup"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
SNAPSHOT="${BACKUP_DIR}/etcd-snapshot-${TIMESTAMP}.db"

mkdir -p "${BACKUP_DIR}"

echo "== 创建 etcd 快照 =="
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save "${SNAPSHOT}"

echo "== 验证快照状态 =="
ETCDCTL_API=3 etcdctl snapshot status "${SNAPSHOT}"

echo "备份完成：${SNAPSHOT}"
echo "请把备份文件复制到集群之外的位置。"
