#!/usr/bin/env bash
# 权限检查脚本：核对 taskboard 相关身份的权限与 cluster-admin 绑定。
# 用法：bash check-rbac.sh
# 退出码：发现异常绑定时返回 1，否则返回 0。
set -euo pipefail

NAMESPACE="taskboard"
FAILED=0

echo "== 部署账号权限检查 =="
# 部署账号应当能创建 Deployment，不能删除命名空间。
if kubectl auth can-i create deployments \
    --as=system:serviceaccount:taskboard:taskboard-deployer \
    -n "${NAMESPACE}" | grep -q "^yes$"; then
  echo "[通过] 部署账号可以创建 Deployment"
else
  echo "[失败] 部署账号不能创建 Deployment"
  FAILED=1
fi

if kubectl auth can-i delete namespaces \
    --as=system:serviceaccount:taskboard:taskboard-deployer \
    -n "${NAMESPACE}" | grep -q "^no$"; then
  echo "[通过] 部署账号不能删除命名空间"
else
  echo "[失败] 部署账号可以删除命名空间"
  FAILED=1
fi

echo "== 前端账号权限检查 =="
# 前端账号不能读取 Secret。
if kubectl auth can-i get secrets \
    --as=system:serviceaccount:taskboard:taskboard-web \
    -n "${NAMESPACE}" | grep -q "^no$"; then
  echo "[通过] 前端账号不能读取 Secret"
else
  echo "[失败] 前端账号可以读取 Secret"
  FAILED=1
fi

echo "== cluster-admin 绑定清单 =="
kubectl get clusterrolebindings -o json | python3 -c "
import json, sys
data = json.load(sys.stdin)
for binding in data['items']:
    if binding['roleRef']['name'] == 'cluster-admin':
        subjects = binding.get('subjects', [])
        names = ', '.join(f\"{s.get('kind')}/{s.get('name')}\" for s in subjects)
        print(f\"{binding['metadata']['name']}: {names}\")
"

echo "== 绑定总数统计 =="
kubectl get roles,rolebindings -A --no-headers | wc -l

exit "${FAILED}"
