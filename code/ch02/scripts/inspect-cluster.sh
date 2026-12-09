#!/usr/bin/env bash
# 集群状态检查：节点、系统 Pod、资源用量、最近事件四组信息。
# 脚本只收集信息，判断由操作者按第 2 章第 6 节的标准执行。
set -euo pipefail

echo "=== nodes ==="
kubectl get nodes

echo "=== system pods ==="
kubectl get pods -n kube-system

echo "=== resource usage ==="
kubectl top nodes || echo "metrics-server not ready yet"

echo "=== recent events ==="
kubectl get events --sort-by=.lastTimestamp | tail -n 20
