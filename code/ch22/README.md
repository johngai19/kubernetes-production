# 第 22 章配套代码

## 文件清单

| 文件 | 用途 |
|---|---|
| applicationset.yaml | Argo CD ApplicationSet，同一应用向主备两个集群发布 |
| velero-schedule.yaml | Velero 每日备份计划，凌晨两点全量备份，保留 30 天 |
| velero-values.yaml | Velero Helm values，对象存储位置与凭证引用 |
| failover.sh | 故障切换脚本：备库提升、改库地址、扩副本、切 DNS |
| sync-objects.sh | 对象存储跨区域复制比对，输出备用桶缺失的对象 |
| daily-check.sh | 多集群日常巡检：节点、同步、复制延迟、备份、证书 |

## 版本钉点

- Argo CD 3.6.4，两个集群同一版本
- Velero 1.19.0，Helm Chart 12.2.5 安装，Velero 本体版本由 `velero-values.yaml` 的 image 段钉为 v1.19.0

## 运行顺序

1. 注册备用集群到 Argo CD，集群带 `taskboard=true` 标签
2. 应用 ApplicationSet：`kubectl apply -f applicationset.yaml -n argocd`
3. 安装 Velero：`helm install velero vmware-tanzu/velero --version 12.2.5 -n velero --create-namespace -f velero-values.yaml`
4. 应用备份计划：`kubectl apply -f velero-schedule.yaml`
5. 每日巡检：`./daily-check.sh`
