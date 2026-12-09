#!/usr/bin/env bash
# taskboard 回滚脚本：Deployment 回滚到指定历史版本，默认回滚到上一个版本。
# 用法：./rollback.sh [修订版本号]
# 回滚之后做验证：健康检查通过、错误率回到基线、核心业务流程能走通。
# 数据库迁移的回滚要单独处理：先执行反向迁移脚本，再执行本脚本，顺序不能反。
set -euo pipefail

NAMESPACE="taskboard"
DEPLOY="taskboard-api"
DOMAIN="taskboard.example.com"
REVISION="${1:-}"

echo "=== 确认回滚目标 ==="
kubectl -n "$NAMESPACE" rollout history deploy/"$DEPLOY"

if [ -n "$REVISION" ]; then
  echo "回滚到指定修订版本：$REVISION"
  kubectl -n "$NAMESPACE" rollout undo deploy/"$DEPLOY" --to-revision="$REVISION"
else
  echo "回滚到上一个版本"
  kubectl -n "$NAMESPACE" rollout undo deploy/"$DEPLOY"
fi

echo "=== 等待回滚完成 ==="
kubectl -n "$NAMESPACE" rollout status deploy/"$DEPLOY" --timeout=300s

echo "=== 回滚验证：健康检查 ==="
curl -sf "https://$DOMAIN/healthz" || { echo "健康检查失败，按故障流程处理" >&2; exit 1; }
echo "健康检查通过"

echo "=== 回滚验证：Pod 状态 ==="
kubectl -n "$NAMESPACE" get pods -l app="$DEPLOY"
echo "回滚完成，验证结果记入发布档案。"
