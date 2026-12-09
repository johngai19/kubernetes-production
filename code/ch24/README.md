# 第 24 章配套代码

## 文件清单

| 文件 | 用途 |
|---|---|
| release-check.sh | 发布前检查脚本：镜像、配置、数据、容量、回滚五类 |
| rollback.sh | 回滚脚本：Deployment 回滚到指定历史版本并验证 |
| postmortem-template.md | 事故复盘模板：时间线、根因、改进项 |
| readiness-checklist.md | 生产就绪总检查表：八类检查项 |
| taskboard-final.md | taskboard 最终形态资源清单与版本钉点 |

## 版本钉点

- Kubernetes 1.37.4、Argo CD 3.6.4、Prometheus 3.16.0、Grafana 13.4.0
- Karpenter 1.15.2、KEDA 2.21.1、Velero 1.19.0、kagent 1.0.1

## 运行顺序

1. 发布前执行：`./release-check.sh`，全部通过才能发布
2. 发布后观察 24 小时，指标偏离超过 20% 就分析原因
3. 需要回滚时执行：`./rollback.sh [修订版本号]`
4. 事故之后按 `postmortem-template.md` 写复盘
