#!/usr/bin/env bash
# Secret 轮换脚本：更新数据库密码并滚动更新 API 服务。
# 用法：NEW_PASSWORD='<新密码>' bash rotate-secret.sh
# 前置条件：数据库里已创建新密码并保留旧密码，旧密码在确认后删除。
# 退出码：滚动更新失败或者就绪检查失败时返回 1。
set -euo pipefail

NAMESPACE="taskboard"
SECRET_NAME="taskboard-db-credentials"
NEW_PASSWORD="${NEW_PASSWORD:?请用环境变量 NEW_PASSWORD 传入新密码}"

echo "== 更新 Secret =="
kubectl create secret generic "${SECRET_NAME}" \
  --from-literal=username=taskboard \
  --from-literal=password="${NEW_PASSWORD}" \
  --namespace="${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

echo "== 滚动更新 API 服务 =="
kubectl rollout restart deployment/taskboard-api -n "${NAMESPACE}"
kubectl rollout status deployment/taskboard-api -n "${NAMESPACE}"

echo "== 就绪检查 =="
kubectl exec -n "${NAMESPACE}" deploy/taskboard-api -- \
  curl -s http://localhost:8080/readyz

echo "轮换完成，确认应用正常后删除数据库里的旧密码。"
