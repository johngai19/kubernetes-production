"""taskboard API 服务的结构化日志模块。

按第 13 章的字段约定输出一行 JSON 日志：
通用字段 ts、level、service、msg，请求字段 trace_id、user_id、
duration_ms、status、error。敏感字段在写日志之前过滤。
"""

import json
import logging
import sys
import time
import uuid
from contextvars import ContextVar

# 请求上下文里的 trace_id，由中间件在入口生成。
current_trace_id: ContextVar[str] = ContextVar("trace_id", default="")
current_user_id: ContextVar[str] = ContextVar("user_id", default="")

# 写日志之前必须过滤的字段名，值替换成 [redacted]。
REDACTED_KEYS = {"password", "token", "authorization", "cookie", "secret"}


def redact(payload):
    """递归替换敏感字段的值。"""
    if isinstance(payload, dict):
        return {
            key: "[redacted]" if key.lower() in REDACTED_KEYS else redact(value)
            for key, value in payload.items()
        }
    if isinstance(payload, list):
        return [redact(value) for value in payload]
    return payload


def new_trace_id():
    """生成新的 trace_id，与第 15 章的追踪共用同一标识。"""
    return uuid.uuid4().hex


class JsonFormatter(logging.Formatter):
    """把日志记录写成一行 JSON，字段名按第 13 章约定。"""

    def format(self, record):
        payload = {
            "ts": self.formatTime(record, "%Y-%m-%dT%H:%M:%S.")
            + f"{record.msecs:03.0f}Z",
            "level": record.levelname.lower(),
            "service": "taskboard-api",
            "msg": record.getMessage(),
        }
        trace_id = current_trace_id.get()
        if trace_id:
            payload["trace_id"] = trace_id
        user_id = current_user_id.get()
        if user_id:
            payload["user_id"] = user_id
        for key in ("duration_ms", "status", "error"):
            if hasattr(record, key):
                payload[key] = getattr(record, key)
        if record.exc_info:
            payload["error"] = self.formatException(record.exc_info)
        return json.dumps(redact(payload), ensure_ascii=False)


def build_logger(name="taskboard"):
    """建一个写标准输出的 JSON 日志器，服务启动时调用一次。"""
    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(JsonFormatter())
    logger = logging.getLogger(name)
    logger.addHandler(handler)
    logger.setLevel(logging.INFO)
    logger.propagate = False
    return logger


logger = build_logger()


def log_request(method, path, status, duration_ms):
    """记一次请求的一行汇总日志，一次请求只记一行。"""
    logger.info(
        "%s %s", method, path,
        extra={
            "duration_ms": round(duration_ms, 1),
            "status": status,
        },
    )


def timed(func):
    """装饰器：记被装饰函数的耗时，耗时进 duration_ms 字段。"""
    import functools

    @functools.wraps(func)
    def wrapper(*args, **kwargs):
        start = time.monotonic()
        try:
            return func(*args, **kwargs)
        finally:
            duration_ms = (time.monotonic() - start) * 1000
            logger.info(
                "%s finished", func.__name__,
                extra={"duration_ms": round(duration_ms, 1)},
            )

    return wrapper


if __name__ == "__main__":
    current_trace_id.set(new_trace_id())
    current_user_id.set("u_1042")
    log_request("GET", "/boards", 200, 42.3)
    logger.error("database query failed", extra={"error": "connection refused", "retry": 2})
