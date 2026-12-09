#!/usr/bin/env python3
"""集群健康检查脚本，输出通过与失败的检查项。

用法：
    python3 cluster_health_check.py
"""

import json
import subprocess
import sys


def run_kubectl(args):
    result = subprocess.run(
        ["kubectl"] + args, capture_output=True, text=True, timeout=60
    )
    if result.returncode != 0:
        raise RuntimeError(f"kubectl {' '.join(args)} 失败：{result.stderr}")
    return result.stdout


def check_nodes():
    output = run_kubectl(["get", "nodes", "-o", "json"])
    nodes = json.loads(output)["items"]
    failed = []
    for node in nodes:
        name = node["metadata"]["name"]
        ready = any(
            c["type"] == "Ready" and c["status"] == "True"
            for c in node["status"].get("conditions", [])
        )
        if not ready:
            failed.append(name)
    return len(nodes), failed


def check_system_pods():
    output = run_kubectl(["get", "pods", "-n", "kube-system", "-o", "json"])
    pods = json.loads(output)["items"]
    failed = []
    for pod in pods:
        name = pod["metadata"]["name"]
        phase = pod["status"].get("phase", "")
        if phase != "Running":
            failed.append(f"{name} ({phase})")
    return len(pods), failed


def check_taskboard_pods():
    output = run_kubectl(["get", "pods", "-n", "taskboard", "-o", "json"])
    pods = json.loads(output)["items"]
    failed = []
    for pod in pods:
        name = pod["metadata"]["name"]
        phase = pod["status"].get("phase", "")
        if phase != "Running":
            failed.append(f"{name} ({phase})")
    return len(pods), failed


def main():
    checks = [
        ("节点状态", check_nodes),
        ("控制面 Pod 状态", check_system_pods),
        ("taskboard Pod 状态", check_taskboard_pods),
    ]
    failed_checks = []
    for name, func in checks:
        try:
            total, failed = func()
        except RuntimeError as exc:
            print(f"[失败] {name}：{exc}")
            failed_checks.append(name)
            continue
        if failed:
            print(f"[失败] {name}：{len(failed)}/{total} 项异常")
            for item in failed:
                print(f"    - {item}")
            failed_checks.append(name)
        else:
            print(f"[通过] {name}：{total} 项全部正常")
    print()
    if failed_checks:
        print(f"失败 {len(failed_checks)} 项：{', '.join(failed_checks)}")
        return 1
    print("全部检查通过。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
