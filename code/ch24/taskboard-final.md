# taskboard 最终形态资源清单

走完 24 章之后的 taskboard 资源总表。清单每月更新一次，更新的责任人是值班负责人。
清单与集群状态不一致时，以集群状态为准，清单立刻修订。

## 命名空间

| 命名空间 | 用途 |
|---|---|
| taskboard | 应用本体：前端、API、数据库、缓存、队列 |
| argocd | Argo CD 3.6.4，GitOps 交付 |
| velero | Velero 1.19.0，备份与恢复 |
| monitoring | Prometheus 3.16.0、Grafana 13.4.0、Loki 3.7.11 |
| kagent | kagent 1.0.1 控制器、界面、工具服务器 |
| ate-system | Agent Substrate 控制面与数据面 |
| podcertificate-controller-system | PodCertificate 控制器 |

## 工作负载

| 资源 | 副本数 | 扩缩容 |
|---|---|---|
| taskboard-api Deployment | 5（HPA 3–20，CPU 目标 70%） | HPA + Karpenter 1.15.2 |
| taskboard-frontend Deployment | 3 | HPA |
| taskboard-db StatefulSet | 主 1 备 1（跨区域流复制） | 不配 HPA，VPA Off 模式给推荐值 |
| taskboard-redis StatefulSet | 3 | 不配 HPA |
| taskboard-importer Deployment | 0–10（KEDA 按队列深度） | KEDA 2.21.1 |

## 网络与安全

- Ingress：主域名与备用域名，TLS 证书由 cert-manager 1.21.3 签发
- CNI 与网络策略：Cilium 1.20.5，Gateway API CRD 1.7.0
- RBAC：各 ServiceAccount 最小权限，限于自己的命名空间
- Pod 安全标准：受限级别
- 准入控制：Kyverno 1.20.0、OPA Gatekeeper 3.23.1

## 数据与灾备

- PostgreSQL 主备流复制，RPO 5 秒，备库在新加坡区域
- Velero 每日凌晨两点全量备份，保留 30 天
- 对象存储跨区域复制，附件随主区域写入复制到备用区域
- RTO 30 分钟，完整演练每半年一次

## 版本钉点（版本锁定表核定版）

- Kubernetes 1.37.4、kubectl 1.37.4、k3d 5.9.0、k3s v1.37.2+k3s1
- containerd 2.4.3、etcd 3.7.4、Helm 4.3.3、Kustomize 5.8.3
- Argo CD 3.6.4、Prometheus 3.16.0、Grafana 13.4.0、Cilium 1.20.5
- cert-manager 1.21.3、Karpenter 1.15.2、KEDA 2.21.1、Velero 1.19.0
- kagent 1.0.1、Loki 3.7.11、OpenTelemetry Collector 0.166.0
