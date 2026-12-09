#!/usr/bin/env bash
# 查看应用服务容器的日志。传入容器名可以查看其他服务，例如：
#   ./scripts/logs.sh postgres
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose logs -f "${1:-api}"
