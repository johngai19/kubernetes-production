#!/usr/bin/env bash
# kagent 1.0.1 Helm 安装脚本（生产路径）：六个发布按顺序执行。
# 版本钉点：kagent 1.0.1；Substrate 各发布的版本以官方安装文档的配套关系为准。
# 生产安装前准备：自备 PostgreSQL 15+（kagent 与 Substrate 各一个 schema），
# 自备对象存储（快照存放），控制器认证改成 TokenReview 或前置认证代理。
set -euo pipefail

# 1. CRD：kagent 与 Substrate 的自定义资源定义
helm upgrade --install kagent-crds oci://ghcr.io/kagent-dev/kagent/helm/kagent-crds \
  --version 1.0.1 --namespace kagent --create-namespace
helm upgrade --install substrate-crds oci://ghcr.io/kagent-dev/substrate/helm/substrate-crds \
  --namespace ate-system --create-namespace

# 2. Substrate 证书控制器与节点代理
helm upgrade --install substrate-podcert oci://ghcr.io/kagent-dev/substrate/helm/substrate-podcert \
  --namespace podcertificate-controller-system --create-namespace
helm upgrade --install substrate-atelet oci://ghcr.io/kagent-dev/substrate/helm/substrate-atelet \
  --namespace ate-system

# 3. Substrate 本体与 kagent 本体
helm upgrade --install substrate oci://ghcr.io/kagent-dev/substrate/helm/substrate \
  --namespace ate-system
helm upgrade --install kagent oci://ghcr.io/kagent-dev/kagent/helm/kagent \
  --version 1.0.1 --namespace kagent -f kagent-values.yaml

echo "=== 检查三个命名空间的 Pod 状态 ==="
kubectl get pods -n kagent
kubectl get pods -n ate-system
kubectl get pods -n podcertificate-controller-system
