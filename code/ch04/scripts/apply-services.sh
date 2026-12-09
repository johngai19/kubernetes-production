#!/usr/bin/env bash
# 部署 taskboard 对外访问的 Service：NodePort 与 LoadBalancer 各一份，
# 选择器相同，后端 Pod 是同一组前端 Pod。
set -euo pipefail
cd "$(dirname "$0")/.."
kubectl apply -f service-nodeport.yaml
kubectl apply -f service-loadbalancer.yaml
kubectl get svc taskboard-web-nodeport taskboard-web-lb
kubectl get endpoints taskboard-web-nodeport taskboard-web-lb
