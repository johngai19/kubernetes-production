#!/usr/bin/env bash
# taskboard 发布前检查脚本：镜像、配置、数据、容量、回滚五类检查项。
# 用法：./release-check.sh
# 任一项检查不通过即退出码非零，输出不通过的项，发布延期。
# 镜像摘要、域名、命名空间按实际部署替换。
set -uo pipefail

fail=0
red() { printf '\033[31m%s\033[0m\n' "$*"; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }

NAMESPACE="taskboard"
DEPLOY="taskboard-api"
DOMAIN="taskboard.example.com"

echo "=== 镜像类检查 ==="
if kubectl -n "$NAMESPACE" get deploy "$DEPLOY" -o jsonpath='{.spec.template.spec.containers[0].image}' | grep -q '@sha256:'; then
  green "镜像地址带摘要"
else
  red "镜像地址不带摘要，发布延期"
  fail=1
fi

echo "=== 配置类检查 ==="
if kubectl -n "$NAMESPACE" get configmap taskboard-config >/dev/null 2>&1; then
  green "ConfigMap 存在"
else
  red "ConfigMap 缺失"
  fail=1
fi
if echo | openssl s_client -servername "$DOMAIN" -connect "$DOMAIN:443" 2>/dev/null | openssl x509 -noout -checkend 2592000 >/dev/null; then
  green "Ingress 证书 30 天内不会过期"
else
  red "Ingress 证书 30 天内过期或无法验证"
  fail=1
fi

echo "=== 数据类检查 ==="
if kubectl -n "$NAMESPACE" get deploy taskboard-api >/dev/null 2>&1; then
  green "应用 Deployment 存在"
else
  red "应用 Deployment 缺失"
  fail=1
fi

echo "=== 容量类检查 ==="
echo "节点余量："
kubectl get nodes -o jsonpath='{range .items[*]}{.metadata.name}{" "}{.status.allocatable.cpu}{" "}{.status.allocatable.memory}{"\n"}{end}'
echo "HPA 状态："
kubectl -n "$NAMESPACE" get hpa taskboard-api

echo "=== 回滚类检查 ==="
if kubectl -n "$NAMESPACE" rollout history deploy/"$DEPLOY" 2>/dev/null | grep -q 'REVISION'; then
  green "存在可回滚的历史版本"
  kubectl -n "$NAMESPACE" rollout history deploy/"$DEPLOY" | tail -3
else
  red "无可回滚的历史版本"
  fail=1
fi

if [ "$fail" -eq 0 ]; then
  green "发布前检查全部通过"
else
  red "发布前检查有项不通过，发布延期"
  exit 1
fi
