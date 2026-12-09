#!/usr/bin/env bash
# DNS 测试：在测试 Pod 里执行四组解析，验证命名空间内外的解析规则。
# 同一命名空间短名字、跨命名空间名字加后缀、Headless Pod 名字、集群外名字。
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl apply -f dns-test.yaml
kubectl wait --for=condition=Ready pod/dns-test --timeout=120s

echo "=== same namespace ==="
kubectl exec dns-test -- nslookup taskboard-api
echo "=== cross namespace ==="
kubectl exec dns-test -- nslookup kube-dns.kube-system
echo "=== headless pod name ==="
kubectl exec dns-test -- nslookup taskboard-postgres-0.taskboard-postgres
echo "=== external name ==="
kubectl exec dns-test -- nslookup kubernetes.default
