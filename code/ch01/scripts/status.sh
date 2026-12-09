#!/usr/bin/env bash
# 查看 taskboard 四个容器的运行状态。
set -euo pipefail
cd "$(dirname "$0")/.."
docker compose ps
