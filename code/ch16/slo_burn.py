"""错误预算燃尽率计算脚本。

从 Prometheus 查询 taskboard 的错误率，算出各窗口的燃尽率与预算耗尽时间，
输出一份纯文本报告。燃尽率 = 实际错误率 / 预算错误率，
预算 0.1% 对应 SLO 99.9%。

用法：
    python3 slo_burn.py --prometheus http://localhost:9090 --budget 0.001
"""

import argparse
import json
import sys
import urllib.parse
import urllib.request


def query(prometheus_url, expr):
    """对 Prometheus 执行一次即时查询，返回第一个样本的值。"""
    params = urllib.parse.urlencode({"query": expr})
    url = prometheus_url.rstrip("/") + "/api/v1/query?" + params
    with urllib.request.urlopen(url, timeout=30) as response:
        payload = json.load(response)
    if payload.get("status") != "success":
        raise RuntimeError("query failed: " + json.dumps(payload))
    results = payload["data"]["result"]
    if not results:
        return None
    return float(results[0]["value"][1])


def error_ratio(prometheus_url, window, budget):
    """算指定窗口的错误率与燃尽率，返回 (错误率, 燃尽率)。"""
    expr = (
        "sum by (service) (rate(taskboard_http_requests_total"
        f'{{namespace="taskboard", status=~"5.."}}[{window}]))'
        " / sum by (service) (rate(taskboard_http_requests_total"
        f'{{namespace="taskboard"}}[{window}]))'
    )
    ratio = query(prometheus_url, expr)
    if ratio is None:
        return None, None
    return ratio, ratio / budget


def main():
    parser = argparse.ArgumentParser(description="taskboard 错误预算燃尽率报告")
    parser.add_argument("--prometheus", default="http://localhost:9090",
                        help="Prometheus 地址")
    parser.add_argument("--budget", type=float, default=0.001,
                        help="错误预算比例，默认 0.001 对应 SLO 99.9%")
    args = parser.parse_args()

    windows = ["5m", "30m", "1h", "6h"]
    print(f"SLO 99.9%，错误预算 {args.budget * 100:.2f}%，30 天合 43.2 分钟")
    print(f"{'窗口':>6} {'错误率':>10} {'燃尽率':>8} {'预算耗尽':>10}")
    for window in windows:
        ratio, burn = error_ratio(args.prometheus, window, args.budget)
        if ratio is None:
            print(f"{window:>6} {'无数据':>10}")
            continue
        if burn > 0:
            hours_left = 30 * 24 * args.budget / ratio
            eta = f"{hours_left:.1f} 小时"
        else:
            eta = "-"
        print(f"{window:>6} {ratio * 100:>9.3f}% {burn:>8.1f} {eta:>10}")

    ratio_30d, _ = error_ratio(args.prometheus, "30d", args.budget)
    if ratio_30d is not None:
        remaining = 1 - ratio_30d / args.budget
        print(f"30 天错误预算剩余：{remaining * 100:.1f}%")
        if remaining < 0.2:
            print("预算剩余低于 20%，按第 16 章的发布规范停发新功能。")
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
