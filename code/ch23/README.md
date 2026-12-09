# 第 23 章配套代码

## 文件清单

| 文件 | 用途 |
|---|---|
| install.sh | kagent 1.0.1 CLI 安装，演示与评估路径 |
| helm-install.sh | kagent 1.0.1 Helm 安装，六个发布按顺序执行 |
| kagent-values.yaml | 工具服务器收窄配置，只读双开关 |
| harness.yaml | taskboard-ops 的 Harness，内置 Go 引擎 |
| agenttemplate.yaml | taskboard-ops 的 AgentTemplate，只读运维助手 |
| agent.yaml | taskboard-ops 的 Agent，配对模板与 Harness |
| toolserver.yaml | RemoteMCPServer 示例，actorJwt 认证 |
| check-agent.py | 检查 Agent 四个状态条件是否全部为 True |

## 版本钉点

- kagent 1.0.1（GA 1.0.0 于 2026-11-09，1.0.1 于 2026-11-12）
- Kubernetes 1.37.4 基线，kagent 1.0 要求 Kubernetes 1.37 或更高
- API 组 `api.kagent.dev/v1alpha3`
- kagent-tool-server 0.3.0，随安装发布钉死

## 运行顺序

1. 演示安装：`./install.sh`；生产安装：`./helm-install.sh`
2. 检查三个命名空间的 Pod 与默认 WorkerPool
3. 按顺序应用三件套：`kubectl apply -f harness.yaml -f agenttemplate.yaml -f agent.yaml -n kagent`
4. 检查状态：`python3 check-agent.py --agent taskboard-ops --namespace kagent`
