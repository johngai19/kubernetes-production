#!/usr/bin/env bash
# 节点维护脚本：驱逐 Pod、升级 kubelet、恢复调度。
# 用法：bash node-maintenance.sh <节点名> <目标版本>
# 示例：bash node-maintenance.sh n4901-worker-1 1.37.4-00
# 一次只升级一个节点，升级完成后检查该节点上的 Pod 状态。
set -euo pipefail

NODE="${1:?用法：bash node-maintenance.sh <节点名> <目标版本>}"
VERSION="${2:?用法：bash node-maintenance.sh <节点名> <目标版本>}"

echo "== 标记节点不可调度并驱逐 Pod =="
kubectl cordon "${NODE}"
kubectl drain "${NODE}" --ignore-daemonsets --delete-emptydir-data --timeout=300s

echo "== 升级 kubelet 与 kubeadm =="
apt-get update
apt-get install -y "kubelet=${VERSION}" "kubeadm=${VERSION}"
systemctl restart kubelet

echo "== 恢复调度并检查节点版本 =="
kubectl uncordon "${NODE}"
kubectl get nodes

echo "节点 ${NODE} 升级完成，确认节点上的 Pod 全部处于 Running 状态。"
