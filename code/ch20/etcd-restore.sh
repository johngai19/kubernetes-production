#!/usr/bin/env bash
# etcd 恢复脚本：在控制面节点上执行，恢复前先创建一次新的快照。
# 用法：bash etcd-restore.sh <快照文件路径>
# 恢复操作期间集群不可用，应当安排在维护窗口内进行。
# 恢复后集群回到快照时间点的状态，快照之后创建的对象全部丢失。
set -euo pipefail

SNAPSHOT="${1:?用法：bash etcd-restore.sh <快照文件路径>}"

echo "== 恢复前备份当前 etcd =="
bash "$(dirname "$0")/etcd-backup.sh"

echo "== 从快照恢复到新数据目录 =="
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot restore "${SNAPSHOT}" --data-dir=/var/lib/etcd-restored

echo "== 停止 kubelet 并替换数据目录 =="
systemctl stop kubelet
mv /var/lib/etcd /var/lib/etcd-old
mv /var/lib/etcd-restored /var/lib/etcd

echo "== 启动 kubelet =="
systemctl start kubelet

echo "恢复完成，检查节点状态与业务 Pod 状态。"
kubectl get nodes
kubectl get pods -n kube-system
