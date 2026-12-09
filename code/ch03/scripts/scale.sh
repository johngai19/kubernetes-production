#!/usr/bin/env bash
# 调整应用服务副本数：./scripts/scale.sh 5
# 调整之后确认新 Pod 进入 Running 状态。
set -euo pipefail
REPLICAS="${1:-3}"
kubectl scale deployment taskboard-api --replicas="$REPLICAS"
kubectl rollout status deployment taskboard-api
kubectl get pods -l app=taskboard-api -o wide
