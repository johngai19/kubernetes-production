#!/usr/bin/env python3
"""taskboard API 压测负载生成器。

用途：给第 21 章的 HPA 压测制造持续的 CPU 负载，观察副本数爬升与回落。
运行方式：
    python3 loadgen.py --url http://localhost:8080/api/boards --duration 600 --workers 8
先用 kubectl port-forward 把 taskboard API 暴露到本地，再运行本脚本。
参数说明：
    --url       列表接口地址，默认指向本地转发的 API。
    --duration  压测持续秒数，默认 600 秒。
    --workers   并发工作线程数，默认 8。
    --interval  每两次请求之间的间隔秒数，默认 0.05。
压测期间另开一个终端，每 30 秒执行一次 kubectl get hpa taskboard-api -n taskboard，
记录副本数从 3 爬升到稳定的全过程。压测结束后等待缩容稳定窗口走完，
再记录副本数回落到 3 的时间。
"""

import argparse
import threading
import time
import urllib.request
import urllib.error


def worker(url, interval, stop_time, stats, lock):
    """单个工作线程：循环请求列表接口，直到到达停止时间。"""
    while time.time() < stop_time:
        try:
            with urllib.request.urlopen(url, timeout=10) as resp:
                resp.read()
            with lock:
                stats["ok"] += 1
        except urllib.error.URLError:
            with lock:
                stats["fail"] += 1
        except Exception:
            with lock:
                stats["fail"] += 1
        time.sleep(interval)


def main():
    parser = argparse.ArgumentParser(description="taskboard API 压测负载生成器")
    parser.add_argument("--url", default="http://localhost:8080/api/boards",
                        help="列表接口地址")
    parser.add_argument("--duration", type=int, default=600,
                        help="压测持续秒数")
    parser.add_argument("--workers", type=int, default=8,
                        help="并发工作线程数")
    parser.add_argument("--interval", type=float, default=0.05,
                        help="每两次请求之间的间隔秒数")
    args = parser.parse_args()

    stats = {"ok": 0, "fail": 0}
    lock = threading.Lock()
    stop_time = time.time() + args.duration

    threads = []
    for _ in range(args.workers):
        t = threading.Thread(target=worker,
                             args=(args.url, args.interval, stop_time, stats, lock))
        t.start()
        threads.append(t)

    print(f"压测开始：{args.workers} 个线程，持续 {args.duration} 秒，目标 {args.url}")
    for t in threads:
        t.join()

    total = stats["ok"] + stats["fail"]
    print(f"压测结束：成功 {stats['ok']} 次，失败 {stats['fail']} 次，共 {total} 次")


if __name__ == "__main__":
    main()
