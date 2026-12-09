#!/usr/bin/env bash
# Argo CD 3.6.4 安装脚本（官方清单安装）
# 集群基线：Kubernetes 1.37.4，Argo CD 3.6.x 要求 Kubernetes 1.34-1.37。
# 用法：bash argocd-install.sh
# 安装完成后按脚本末尾的提示取出初始管理员密码并立即修改。
set -euo pipefail

NAMESPACE="argocd"
VERSION="v3.6.4"

echo "==> 创建命名空间 ${NAMESPACE}"
kubectl create namespace "${NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f -

echo "==> 安装 Argo CD ${VERSION}"
kubectl apply -n "${NAMESPACE}" \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${VERSION}/manifests/install.yaml"

echo "==> 等待全部组件 Pod 进入 Running 状态"
kubectl wait --for=condition=ready pod \
  -l app.kubernetes.io/part-of=argocd \
  -n "${NAMESPACE}" --timeout=600s

echo "==> 组件状态"
kubectl get pods -n "${NAMESPACE}"

echo "==> 初始管理员密码（登录后立即修改）："
kubectl -n "${NAMESPACE}" get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d
echo ""
echo "==> 界面访问（端口转发）：kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo "==> 浏览器打开 https://localhost:8080 ，用户名 admin"
