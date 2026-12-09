# 第 21 章配套代码

## 文件清单

| 文件 | 用途 |
|---|---|
| hpa-taskboard.yaml | taskboard API 的 HPA 清单，CPU 利用率目标 70% |
| vpa-taskboard.yaml | taskboard API 的 VPA 清单，Off 模式只给推荐值 |
| karpenter-nodepool.yaml | Karpenter NodePool 与 EC2NodeClass，面向云上集群 |
| scaler-rbac.yaml | 定时扩缩容 CronJob 专用的最小权限 Role |
| cron-scale.yaml | 工作日高峰前后的 minReplicas 定时调整 |
| keda-scaledobject.yaml | 批量导入消费者的事件驱动扩缩容 |
| loadgen.py | HPA 压测负载生成器 |

## 运行顺序

1. 部署 HPA 与 VPA 清单：`kubectl apply -f hpa-taskboard.yaml -f vpa-taskboard.yaml`
2. 检查 HPA 状态：`kubectl get hpa taskboard-api -n taskboard`
3. 用 `kubectl port-forward` 暴露 taskboard API，再运行 `python3 loadgen.py`
4. Karpenter 清单只在云上集群应用，本地 k3d 集群用 `kubectl apply --dry-run=server` 检查字段
5. KEDA 清单需先安装 KEDA 再应用
