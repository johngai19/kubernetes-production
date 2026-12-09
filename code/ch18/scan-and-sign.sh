#!/usr/bin/env bash
# 镜像扫描、签名与验证脚本
# 用法：bash scan-and-sign.sh <镜像地址>
# 依赖：trivy、cosign、docker
# 退出码：发现高危或者严重漏洞、签名验证失败时返回 1。
set -euo pipefail

IMAGE="${1:?用法：bash scan-and-sign.sh <镜像地址>}"
REPORT="scan-report.json"

echo "== Trivy 扫描 ${IMAGE} =="
trivy image --severity HIGH,CRITICAL --exit-code 1 "${IMAGE}"
trivy image --format json --output "${REPORT}" "${IMAGE}"

echo "== 汇总扫描报告 =="
python3 summarize_scan.py "${REPORT}"

echo "== cosign 签名 =="
# 私钥文件 cosign.key 保存在持续集成系统里，不提交到仓库。
cosign sign --key cosign.key "${IMAGE}"

echo "== cosign 验证 =="
cosign verify --key cosign.pub "${IMAGE}"

echo "全部步骤通过。"
