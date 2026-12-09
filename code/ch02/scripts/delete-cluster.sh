#!/usr/bin/env bash
# 删除 taskboard 演示集群：删除控制面与工作节点容器，清理 k3d 网络，
# 同时清理对应的 kubeconfig 上下文。演示结束之后执行，保持环境干净。
set -euo pipefail
cd "$(dirname "$0")/.."
k3d cluster delete taskboard
docker ps --format '{{.Names}}' | grep -i k3d || echo "no k3d containers left"
kubectl config get-contexts
