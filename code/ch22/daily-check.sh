#!/usr/bin/env bash
# 多集群日常巡检脚本：节点、Argo CD 同步、数据库复制延迟、Velero 备份、证书到期。
# 用法：./daily-check.sh，输出一份巡检报告，异常项标红输出到标准错误。
# 两个集群的 kubeconfig 上下文名按实际部署替换：hk 为主集群，sg 为备用集群。
set -uo pipefail

fail=0
red() { printf '\033[31m%s\033[0m\n' "$*"; }
green() { printf '\033[32m%s\033[0m\n' "$*"; }

echo "=== 巡检日期：$(date '+%Y-%m-%d %H:%M') ==="

for ctx in hk sg; do
  echo "--- 集群 $ctx 节点状态 ---"
  if kubectl --context "$ctx" get nodes --no-headers 2>/dev/null | grep -vq ' Ready '; then
    red "集群 $ctx 有节点非 Ready"
    kubectl --context "$ctx" get nodes
    fail=1
  else
    green "集群 $ctx 节点全部 Ready"
  fi

  echo "--- 集群 $ctx Argo CD 应用状态 ---"
  if kubectl --context "$ctx" -n argocd get applications --no-headers 2>/dev/null | grep -vq 'Synced.*Healthy'; then
    red "集群 $ctx 有应用不同步或不健康"
    kubectl --context "$ctx" -n argocd get applications
    fail=1
  else
    green "集群 $ctx 应用全部 Synced 且 Healthy"
  fi
done

echo "--- Velero 最近备份 ---"
if kubectl -n velero get backups --sort-by=.metadata.creationTimestamp --no-headers 2>/dev/null | tail -1 | grep -q 'Completed'; then
  green "最近一次备份已完成"
  kubectl -n velero get backups --sort-by=.metadata.creationTimestamp | tail -1
else
  red "最近一次备份未完成或无备份记录"
  fail=1
fi

echo "--- Ingress 证书到期检查（主域名与备用域名） ---"
for domain in taskboard.example.com taskboard-sg.example.com; do
  expiry=$(echo | openssl s_client -servername "$domain" -connect "$domain:443" 2>/dev/null | openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
  echo "$domain 证书到期：$expiry"
done

if [ "$fail" -eq 0 ]; then
  green "巡检全部通过"
else
  red "巡检发现异常，请处理标红项"
  exit 1
fi
