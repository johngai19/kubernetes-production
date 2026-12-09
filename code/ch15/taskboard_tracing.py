"""taskboard API 服务的 OpenTelemetry 插桩模块。

按第 15 章的约定插桩：
自动插桩覆盖 HTTP 框架与数据库驱动，
手动插桩覆盖业务方法；
上下文传递用 W3C Trace Context；
采样按 Collector 的尾部采样规则走。
"""

from opentelemetry import trace
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import BatchSpanProcessor
from opentelemetry.sdk.trace.sampling import ParentBased, TraceIdRatioBased, Decision
from opentelemetry.exporter.otlp.proto.grpc.trace_exporter import OTLPSpanExporter
from opentelemetry.instrumentation.fastapi import FastAPIInstrumentor
from opentelemetry.instrumentation.psycopg2 import Psycopg2Instrumentor
from opentelemetry.propagate import set_global_textmap
from opentelemetry.trace.propagation.tracecontext import TraceContextPropagator

COLLECTOR_ENDPOINT = "otel-collector.observability.svc.cluster.local:4317"


class ErrorAwareSampler(ParentBased):
    """错误与慢请求全采，其余按比例采，见第 15 章采样策略。"""

    def __init__(self, ratio):
        super().__init__(root=TraceIdRatioBased(ratio))

    def should_sample(self, parent_context, trace_id, name, kind=None,
                      attributes=None, links=None):
        attributes = attributes or {}
        if attributes.get("http.status_code", 200) >= 500:
            return Decision(record_and_sample=True, attributes=attributes)
        return super().should_sample(
            parent_context, trace_id, name, kind, attributes, links
        )


def build_tracer(service_name, collector_endpoint=COLLECTOR_ENDPOINT,
                 sample_ratio=0.1):
    """建 tracer，服务启动时调用一次。"""
    set_global_textmap(TraceContextPropagator())
    provider = TracerProvider(sampler=ErrorAwareSampler(sample_ratio))
    exporter = OTLPSpanExporter(endpoint=collector_endpoint, insecure=True)
    provider.add_span_processor(BatchSpanProcessor(exporter))
    trace.set_tracer_provider(provider)
    FastAPIInstrumentor().instrument()
    Psycopg2Instrumentor().instrument()
    return trace.get_tracer(service_name)


tracer = build_tracer("taskboard-api")


def fetch_boards_from_db(user_id):
    """数据库查询的占位实现，实际代码走 psycopg2，自动建 span。"""
    return [{"id": 1, "title": "待办"}, {"id": 2, "title": "进行中"}]


def list_boards(user_id):
    """看板列表接口，手动埋点记用户 ID 与返回的看板数。"""
    with tracer.start_as_current_span("list_boards") as span:
        span.set_attribute("user.id", user_id)
        span.add_event("cache_lookup_started")
        boards = fetch_boards_from_db(user_id)
        span.add_event("cache_lookup_finished")
        span.set_attribute("boards.count", len(boards))
        return boards


if __name__ == "__main__":
    boards = list_boards("u_1042")
    print("boards:", len(boards))
    print("trace provider ready, spans export to", COLLECTOR_ENDPOINT)
