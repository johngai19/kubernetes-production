#!/usr/bin/env bash
# kagent 1.0.1 CLI 安装脚本（演示与评估路径）。
# 版本钉点：kagent 1.0.1，Kubernetes 1.37.4 基线。
# 前置条件：集群已是 Kubernetes 1.37 或更高；模型提供商的 API 密钥已准备好。
# 生产安装不用本脚本，改走 helm-install.sh，并自备 PostgreSQL 15+ 与对象存储。
set -euo pipefail

# 安装 kagent CLI
curl -sL https://kagent.dev/install | bash

# 用 CLI 安装 kagent 1.0.1，模型提供商为 OpenAI，安装时需要提供 API 密钥。
# 换提供商：把 --provider OpenAI 改成 --provider Anthropic。
kagent install --version v1.0.1 --provider OpenAI

echo "=== 检查三个命名空间的 Pod 状态 ==="
kubectl get pods -n kagent
kubectl get pods -n ate-system
kubectl get pods -n podcertificate-controller-system

echo "=== 检查默认 WorkerPool ==="
kubectl get workerpools -n kagent

echo "=== 检查 CRD 是否就绪 ==="
kubectl get crds | grep kagent
