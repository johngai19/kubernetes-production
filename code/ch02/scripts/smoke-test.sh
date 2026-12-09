#!/usr/bin/env bash
# 冒烟测试：创建 smoke-test Pod，等待它进入 Running 状态，
# 显示它的地址与所在节点。验证 HTTP 响应用端口转发：
#   kubectl port-forward pod/smoke-test 8080:80
# 再开一个终端执行 curl http://localhost:8080。
# 测试通过之后删除：kubectl delete -f smoke-test.yaml
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl apply -f smoke-test.yaml
kubectl wait --for=condition=Ready pod/smoke-test --timeout=120s
kubectl get pod smoke-test -o wide
