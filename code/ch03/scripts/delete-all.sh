#!/usr/bin/env bash
# 删除 taskboard 全部组件。StatefulSet 的持久卷默认保留，
# 需要连同数据一起删除，执行：kubectl delete pvc -l app=taskboard-postgres
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl delete -f web-deployment.yaml --ignore-not-found
kubectl delete -f api-deployment.yaml --ignore-not-found
kubectl delete -f services.yaml --ignore-not-found
kubectl delete -f redis-deployment.yaml --ignore-not-found
kubectl delete -f postgres-statefulset.yaml --ignore-not-found
