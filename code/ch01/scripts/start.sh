#!/usr/bin/env bash
# 启动 taskboard 单机部署：构建应用服务与前端镜像，拉取数据库与缓存镜像，
# 按依赖顺序启动四个容器。启动完成后访问 http://localhost:8080。
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose up -d --build
docker compose ps
