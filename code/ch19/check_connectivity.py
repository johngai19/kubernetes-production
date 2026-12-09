#!/usr/bin/env python3
"""检查 taskboard 命名空间的 Pod 连通性。

用法：
    python3 check_connectivity.py
"""

import subprocess
import sys


CHECKS = [
    {
        "name": "前端访问 API 服务健康接口",
        "pod": "deploy/taskboard-web",
        "namespace": "taskboard",
        "command": [
            "curl", "-s", "-o", "/dev/null", "-w", "%{http_code}",
            "http://taskboard-api.taskboard.svc.cluster.local:8080/healthz",
        ],
        "expect": "200",
    },
    {
        "name": "API 服务连接数据库端口",
        "pod": "deploy/taskboard-api",
        "namespace": "taskboard",
        "command": [
            "nc", "-zv",
            "taskboard-postgres.taskboard.svc.cluster.local", "5432",
        ],
        "expect": "open",
    },
    {
        "name": "API 服务连接缓存端口",
        "pod": "deploy/taskboard-api",
        "namespace": "taskboard",
        "command": [
            "nc", "-zv",
            "taskboard-redis.taskboard.svc.cluster.local", "6379",
        ],
        "expect": "open",
    },
    {
        "name": "前端直连数据库应当被拒绝",
        "pod": "deploy/taskboard-web",
        "namespace": "taskboard",
        "command": [
            "nc", "-zv", "-w", "3",
            "taskboard-postgres.taskboard.svc.cluster.local", "5432",
        ],
        "expect": "fail",
    },
]


def run_check(check):
    cmd = [
        "kubectl", "exec", "-n", check["namespace"], check["pod"], "--",
    ] + check["command"]
    result = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
    output = (result.stdout + result.stderr).strip()
    if check["expect"] == "fail":
        passed = result.returncode != 0
    else:
        passed = check["expect"] in output
    return passed, output


def main():
    failed = []
    for check in CHECKS:
        try:
            passed, output = run_check(check)
        except subprocess.TimeoutExpired:
            passed, output = False, "检查命令超时"
        status = "通过" if passed else "失败"
        print(f"[{status}] {check['name']}")
        print(f"    输出：{output}")
        if not passed:
            failed.append(check["name"])
    print()
    if failed:
        print(f"失败 {len(failed)} 项：")
        for name in failed:
            print(f"  - {name}")
        return 1
    print("全部检查通过。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
