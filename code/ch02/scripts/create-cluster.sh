#!/usr/bin/env bash
# 创建 taskboard 演示集群（k3d 5.9.0，k3s 镜像 v1.37.2-k3s1）。
# 集群配置文件里已经钉死 k3s 镜像版本，这里不再重复传参。
# 前置条件：Docker 引擎正在运行，kubectl 1.37.4 已经安装。
set -euo pipefail
cd "$(dirname "$0")/.."
k3d cluster create --config k3d-cluster.yaml
kubectl cluster-info
kubectl get nodes
kubectl get pods -n kube-system
