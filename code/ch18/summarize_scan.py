#!/usr/bin/env python3
"""汇总 Trivy 扫描报告里的漏洞，按严重程度排序输出。

用法：
    python3 summarize_scan.py scan-report.json
"""

import json
import sys
from collections import Counter


SEVERITY_ORDER = {"CRITICAL": 0, "HIGH": 1, "MEDIUM": 2, "LOW": 3, "UNKNOWN": 4}


def load_report(path):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def collect_vulnerabilities(report):
    found = []
    for result in report.get("Results", []):
        target = result.get("Target", "")
        for vuln in result.get("Vulnerabilities", []):
            found.append(
                {
                    "target": target,
                    "id": vuln.get("VulnerabilityID", ""),
                    "severity": vuln.get("Severity", "UNKNOWN"),
                    "package": vuln.get("PkgName", ""),
                    "installed": vuln.get("InstalledVersion", ""),
                    "fixed": vuln.get("FixedVersion", ""),
                    "title": vuln.get("Title", ""),
                }
            )
    return found


def print_summary(vulns):
    counts = Counter(v["severity"] for v in vulns)
    print("漏洞总数：", len(vulns))
    for severity in ["CRITICAL", "HIGH", "MEDIUM", "LOW", "UNKNOWN"]:
        if counts[severity]:
            print(f"  {severity}：{counts[severity]}")
    print()
    ordered = sorted(vulns, key=lambda v: SEVERITY_ORDER.get(v["severity"], 9))
    for vuln in ordered:
        fixed = vuln["fixed"] or "暂无修复版本"
        print(
            f"[{vuln['severity']}] {vuln['id']} "
            f"{vuln['package']} {vuln['installed']} -> {fixed}"
        )
        print(f"    位置：{vuln['target']}，标题：{vuln['title']}")


def main(argv):
    if len(argv) != 2:
        print("用法：python3 summarize_scan.py scan-report.json")
        return 2
    report = load_report(argv[1])
    vulns = collect_vulnerabilities(report)
    print_summary(vulns)
    blockers = [v for v in vulns if v["severity"] in ("CRITICAL", "HIGH")]
    if blockers:
        print()
        print("存在高危或者严重漏洞，镜像不能发布。")
        return 1
    print()
    print("没有高危或者严重漏洞，镜像可以发布。")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
