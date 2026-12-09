#!/usr/bin/env bash
# 按标签批量查看 Pod 日志：输出每个 Pod 最近 50 行日志。
# 用法：./scripts/logs-all.sh app=taskboard-api
set -euo pipefail
SELECTOR="${1:-app=taskboard-api}"
for pod in $(kubectl get pods -l "$SELECTOR" -o jsonpath='{.items[*].metadata.name}'); do
  echo "=== $pod ==="
  kubectl logs "$pod" --tail=50 || echo "(no logs)"
done
