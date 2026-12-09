#!/usr/bin/env bash
# 网络状态检查：Service、后端列表、CoreDNS Pod 三组信息。
# 按第 4 章第 9 节的排查顺序执行：DNS、Service、后端列表、kube-proxy、Pod 网络。
set -euo pipefail

echo "=== services ==="
kubectl get svc

echo "=== endpoints ==="
kubectl get endpoints

echo "=== coredns ==="
kubectl get pods -n kube-system -l k8s-app=kube-dns

echo "=== kube-proxy ==="
kubectl get pods -n kube-system -l app=kube-proxy
