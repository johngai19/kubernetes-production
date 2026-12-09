# Kubernetes 从零到高级生产实战 · 配套代码

本书《Kubernetes 从零到高级生产实战》（中文版初稿，2026-12-10）的配套代码仓库。
全书用一个任务看板应用 taskboard（前端 + API 服务 + PostgreSQL + Redis）把
24 章串起来，每章的清单与脚本按章节编号放在 `code/chXX/` 里，读者可以对照
自己写出的清单逐项核对，也可以直接取用复现书中每一步。

## 版本基线（2026-12-10 核定）

| 组件 | 版本 |
|---|---|
| Kubernetes / kubectl | 1.37.4 |
| k3d（演示集群） | 5.9.0（k3s 镜像 v1.37.2） |
| containerd | 2.4.3 |
| etcd | 3.7.4 |
| Helm | 4.3.3 |
| Kustomize | 5.8.3（kubectl 1.37 内嵌 5.8.1） |
| Argo CD | 3.6.4 |
| Prometheus / Grafana | 3.16.0 / 13.4.0 |
| Cilium | 1.20.5 |
| cert-manager | 1.21.3 |
| Karpenter | 1.15.2 |
| Gateway API CRD | 1.7.0 |
| kagent | 1.0.1 |

完整版本锁定表见书中附录 A。演示环境用 k3d 在本地搭建，书中实验全部在该
环境真实跑通；演示结束按第 7 章 7.20 节清理集群、镜像与数据卷。

## 目录结构

```text
code/
├── ch01/  单机容器：taskboard 的 docker-compose 与应用代码
├── ch02/  第一台集群：k3d 集群配置、冒烟测试
├── ch03/  Pod 与工作负载：Deployment、StatefulSet、DaemonSet
├── ch04/  Service 与网络基础：Service、DNS、网络探查
├── ch05/  存储：PV、PVC、StorageClass、快照与备份
├── ch06/  配置与 Secret：ConfigMap、Secret、敏感信息边界
├── ch07/  Deployment 与滚动更新：回滚、金丝雀、蓝绿、发布检查
├── ch08/  Helm 与 Kustomize：taskboard Chart 与覆盖
├── ch09/  Job 与 CronJob：一次性任务与定时任务
├── ch10/  Ingress 与网关：Gateway API 路由、TLS、旧版 Ingress 对照
├── ch11/  Namespace 与多租户：隔离、配额、租户模型
├── ch12/  GitOps 与 Argo CD：声明式交付、同步与漂移处理
├── ch13/  日志：采集、结构化日志、集中式日志
├── ch14/  指标与仪表盘：Prometheus、PromQL、Grafana
├── ch15/  追踪与性能分析：分布式追踪、慢请求定位
├── ch16/  告警与 SLO：告警规则、错误预算、值班与升级
├── ch17/  RBAC 与准入控制：ServiceAccount、Role、准入 webhook
├── ch18/  Pod 安全与镜像安全：安全标准、镜像扫描、供应链
├── ch19/  网络策略与 Secret 治理：NetworkPolicy、轮换、外部密钥管理
├── ch20/  集群运维与升级：节点维护、控制面升级、备份与 etcd 恢复
├── ch21/  自动扩缩容：HPA、VPA、Karpenter、KEDA
├── ch22/  多集群与灾备：多集群模型、跨集群发现、灾备演练
├── ch23/  kagent 与 AI agent 容器运行时：agent 部署、运行与治理
└── ch24/  生产收尾：发布检查清单、回滚、事故复盘、最终形态
```

每章目录里能直接 `kubectl apply` 的清单与辅助脚本按用途分放，个别章节
附 `README.md` 说明本章清单的执行顺序。

## 安全说明

- 仓库里不含任何真实凭证。Secret 清单里的值一律是占位符
  （如 `change-me-in-production`），演示密码只作演示，生产环境按书中
  第 6 章与第 19 章的做法另行生成与管理。
- 演示用的密码与生产用的密码必须分开，演示密码不得复用于生产环境。

## 使用方法

1. 按附录 A 的版本锁定表安装 kubectl、k3d 与 Helm。
2. 按第 2 章创建 k3d 演示集群。
3. 按章节顺序进入 `code/chXX/`，先读该章的产出物清单，再按顺序执行
   清单与脚本；每章末尾的练习围绕当章产出物展开，答案在书中附录 D。
