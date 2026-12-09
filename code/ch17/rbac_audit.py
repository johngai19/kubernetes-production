#!/usr/bin/env python3
"""列出集群内绑定了 cluster-admin 的主体，供每月权限复核使用。

用法：
    python3 rbac_audit.py
"""

import json
import subprocess
import sys


def get_cluster_role_bindings():
    result = subprocess.run(
        ["kubectl", "get", "clusterrolebindings", "-o", "json"],
        capture_output=True,
        text=True,
        timeout=60,
    )
    if result.returncode != 0:
        raise RuntimeError(f"读取 ClusterRoleBinding 失败：{result.stderr}")
    return json.loads(result.stdout)["items"]


def main():
    bindings = get_cluster_role_bindings()
    admins = [b for b in bindings if b["roleRef"]["name"] == "cluster-admin"]
    print(f"cluster-admin 绑定总数：{len(admins)}")
    for binding in admins:
        subjects = binding.get("subjects", [])
        for subject in subjects:
            kind = subject.get("kind", "")
            name = subject.get("name", "")
            namespace = subject.get("namespace", "")
            location = f"（命名空间 {namespace}）" if namespace else ""
            print(f"  - {binding['metadata']['name']}: {kind}/{name}{location}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
