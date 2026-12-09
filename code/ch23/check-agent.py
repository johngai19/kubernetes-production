#!/usr/bin/env python3
"""检查 kagent Agent 的四个状态条件是否全部为 True。

用途：创建 Agent 之后验证它是否就绪，定位失败的条件。
运行方式：
    python3 check-agent.py --agent taskboard-ops --namespace kagent
输出：每个条件的名称、状态、原因与消息；全部为 True 时退出码为 0，否则为 1。
依赖：kubectl 已配置，能访问集群。
"""

import argparse
import json
import subprocess
import sys


def main():
    parser = argparse.ArgumentParser(description="检查 kagent Agent 的状态条件")
    parser.add_argument("--agent", default="taskboard-ops", help="Agent 名")
    parser.add_argument("--namespace", default="kagent", help="命名空间")
    args = parser.parse_args()

    cmd = ["kubectl", "get", "agent", args.agent, "-n", args.namespace, "-o", "json"]
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"读取 Agent 失败：{result.stderr.strip()}")
        return 1

    agent = json.loads(result.stdout)
    conditions = agent.get("status", {}).get("conditions", [])
    if not conditions:
        print("Agent 还没有状态条件，控制器可能正在编译，稍后再查。")
        return 1

    all_ready = True
    for cond in conditions:
        status = cond.get("status")
        print(f"{cond.get('type')}: {status}，原因：{cond.get('reason')}，消息：{cond.get('message')}")
        if status != "True":
            all_ready = False

    warnings = agent.get("status", {}).get("warnings", [])
    for warning in warnings:
        print(f"警告：{warning}")

    if all_ready:
        print("Agent 已就绪，可以创建会话。")
        return 0
    print("Agent 未就绪，按失败条件的消息定位。")
    return 1


if __name__ == "__main__":
    sys.exit(main())
