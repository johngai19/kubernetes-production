#!/usr/bin/env bash
# 停止 taskboard 单机部署并删除容器。数据卷默认保留，再次启动时任务数据还在。
# 连同数据一起清理：./scripts/stop.sh -v
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose down "$@"
