#!/usr/bin/env bash
# 部署 taskboard 全部组件：按依赖顺序应用清单，每个清单应用之后等待 Pod 就绪。
# 部署顺序：数据库、缓存、应用服务、前端。
# 前置条件：taskboard-api:0.1.0 与 taskboard-web:0.1.0 镜像已经导入集群，
# 导入命令：k3d image import taskboard-api:0.1.0 taskboard-web:0.1.0 -c taskboard
set -euo pipefail
cd "$(dirname "$0")/.."

kubectl apply -f postgres-statefulset.yaml
kubectl wait --for=condition=Ready pod/taskboard-postgres-0 --timeout=180s

kubectl apply -f redis-deployment.yaml
kubectl wait --for=condition=Ready pod -l app=taskboard-redis --timeout=120s

kubectl apply -f services.yaml
kubectl apply -f api-deployment.yaml
kubectl wait --for=condition=Ready pod -l app=taskboard-api --timeout=180s

kubectl apply -f web-deployment.yaml
kubectl wait --for=condition=Ready pod -l app=taskboard-web --timeout=120s

kubectl get pods -o wide
