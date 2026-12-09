"""taskboard API 服务的 Prometheus 指标埋点。

按第 14 章的约定埋点：
标签取值有限，path 用路由模板，不用实际路径；
埋点在中间件里做一次，全部请求都经过；
直方图的桶按服务的实际延迟分布设。
"""

import time
from prometheus_client import Counter, Gauge, Histogram, generate_latest
from prometheus_client import CONTENT_TYPE_LATEST

# 桶边界覆盖 5 毫秒到 10 秒，对应 taskboard 的实际延迟分布。
DURATION_BUCKETS = (0.005, 0.01, 0.025, 0.05, 0.1, 0.25, 0.5, 1, 2.5, 5, 10)

HTTP_REQUESTS = Counter(
    "taskboard_http_requests_total",
    "Total HTTP requests",
    ["method", "path", "status"],
)
HTTP_DURATION = Histogram(
    "taskboard_http_request_duration_seconds",
    "HTTP request duration",
    ["method", "path"],
    buckets=DURATION_BUCKETS,
)
BOARDS_CACHED = Gauge(
    "taskboard_boards_cached",
    "Boards currently held in cache",
)
DB_ERRORS = Counter(
    "taskboard_db_errors_total",
    "Total database errors",
    ["operation"],
)


def observe_request(method, path, status, duration, trace_id=""):
    """记一次请求的指标，exemplar 带 trace_id，见第 15 章。"""
    labels = {"method": method, "path": path}
    HTTP_REQUESTS.labels(method=method, path=path, status=status).inc()
    if trace_id:
        HTTP_DURATION.labels(**labels).observe(
            duration, exemplar={"trace_id": trace_id}
        )
    else:
        HTTP_DURATION.labels(**labels).observe(duration)


def observe_db_error(operation):
    """记一次数据库错误，按操作名分组。"""
    DB_ERRORS.labels(operation=operation).inc()


def metrics_response():
    """返回 /metrics 端点的响应体与内容类型。"""
    return generate_latest(), CONTENT_TYPE_LATEST


class MetricsMiddleware:
    """中间件：在请求入口计时，出口埋点，全部请求都经过这里。"""

    def __init__(self, app):
        self.app = app

    def __call__(self, environ, start_response):
        start = time.monotonic()
        status_code = {"value": 200}

        def capturing_start_response(status, headers, exc_info=None):
            status_code["value"] = int(status.split()[0])
            return start_response(status, headers, exc_info)

        try:
            result = self.app(environ, capturing_start_response)
            body = b"".join(result)
        finally:
            duration = time.monotonic() - start
            path = environ.get("PATH_INFO", "/")
            method = environ.get("REQUEST_METHOD", "GET")
            observe_request(method, path, status_code["value"], duration)
        return [body]


if __name__ == "__main__":
    observe_request("GET", "/boards/:id", 200, 0.042, trace_id="4bf92f3577b34da6a3ce929d0e0e4736")
    observe_request("GET", "/boards", 500, 1.83)
    observe_db_error("select")
    print("metrics exposition bytes:", len(metrics_response()[0]))
