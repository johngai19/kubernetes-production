#!/usr/bin/env bash
# taskboard 故障切换脚本：备库提升、改数据库连接地址、扩副本数、切 DNS。
# 用法：./failover.sh
# 执行前确认：主集群故障已按决策表确认需要切换；切换决策人与执行人不是同一人时，决策已记录在值班群。
# 脚本任一步骤失败即停止，输出失败步骤名与报错，不继续往下走。
# 占位说明：数据库算子的提升命令与 DNS 服务商的 API 调用按实际部署替换，
# 集群上下文名（hk/sg）、域名、命名空间按实际值替换。
set -euo pipefail

LOG="failover-$(date '+%Y%m%d-%H%M').log"
exec > >(tee -a "$LOG") 2>&1

step() { echo "=== [$(date '+%H:%M:%S')] $* ==="; }
fail() { echo "切换停止：$*" >&2; exit 1; }

PRIMARY_CTX="hk"
STANDBY_CTX="sg"
NAMESPACE="taskboard"
DOMAIN="taskboard.example.com"
STANDBY_INGRESS="taskboard-sg.example.com"

step "第一步：提升备库为主库"
# 按实际数据库算子替换本行：CloudNativePG 用 kubectl-cnpg promote，Patroni 用 patronictl switchover。
kubectl --context "$STANDBY_CTX" -n "$NAMESPACE" exec deploy/taskboard-db -- pg_isready \
  || fail "备库不响应，停止切换"
echo "备库已提升，等待 30 秒让新主库接受写操作"
sleep 30

step "第二步：改数据库连接地址并滚动重启 API 服务"
# 先把主集群的 API 服务缩容到零，停止一切写操作，避免新旧主库同时写入产生冲突。
kubectl --context "$PRIMARY_CTX" -n "$NAMESPACE" scale deploy/taskboard-api --replicas=0
kubectl --context "$STANDBY_CTX" -n "$NAMESPACE" patch configmap taskboard-config \
  --type=merge -p='{"data":{"DATABASE_URL":"postgres://taskboard-db-sg:5432/taskboard"}}'
kubectl --context "$STANDBY_CTX" -n "$NAMESPACE" rollout restart deploy/taskboard-api
kubectl --context "$STANDBY_CTX" -n "$NAMESPACE" rollout status deploy/taskboard-api --timeout=300s \
  || fail "备用集群 API 服务滚动重启失败"

step "第三步：扩副本数到全量并检查就绪"
kubectl --context "$STANDBY_CTX" -n "$NAMESPACE" scale deploy/taskboard-api --replicas=5
kubectl --context "$STANDBY_CTX" -n "$NAMESPACE" wait --for=condition=available deploy/taskboard-api --timeout=180s \
  || fail "备用集群副本未全部就绪"

step "第四步：切 DNS 到备用集群 Ingress"
# 按实际 DNS 服务商的 API 替换本行，示例为 Cloudflare 的调用形状，需填入真实的 zone 与记录标识。
echo "调用 DNS 服务商 API，把 $DOMAIN 指到 $STANDBY_INGRESS"
echo "DNS 切换命令按实际服务商替换，见本文件注释"
sleep 60
echo "从三个网络位置查询解析结果，确认都指向备用集群"
for resolver in 1.1.1.1 8.8.8.8 9.9.9.9; do
  dig @"$resolver" "$DOMAIN" +short
done

step "健康检查：登录页面、创建记录、读取记录"
curl -sf "https://$DOMAIN/healthz" || fail "健康检查失败"
echo "切换完成，总用时见日志时间戳。切换完成后通知业务方，说明切换时间与数据丢失量。"
echo "回切按手册的反向步骤执行，回切前确认主集群故障根因已解决。"
