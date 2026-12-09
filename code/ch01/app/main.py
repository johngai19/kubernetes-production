"""taskboard 应用服务。

提供任务的创建与查询、健康检查与访问统计四个接口。

依赖通过环境变量注入：

- DATABASE_URL：PostgreSQL 连接串，例如
  postgresql://taskboard:taskboard@postgres:5432/taskboard
- REDIS_URL：Redis 连接串，例如 redis://redis:6379/0

Redis 不可用时访问统计接口返回空统计，不影响任务接口工作。
数据库连接失败时应用启动报错，容器退出后由重启策略拉起。
"""

import os

import psycopg
import redis
from fastapi import FastAPI, HTTPException
from psycopg.rows import dict_row
from pydantic import BaseModel

DATABASE_URL = os.environ.get(
    "DATABASE_URL", "postgresql://taskboard:taskboard@localhost:5432/taskboard"
)
REDIS_URL = os.environ.get("REDIS_URL", "redis://localhost:6379/0")

app = FastAPI(title="taskboard-api")


class TaskCreate(BaseModel):
    """创建任务的请求体。"""

    title: str
    status: str = "todo"


def get_connection():
    """建立一条新的数据库连接。"""
    return psycopg.connect(DATABASE_URL, row_factory=dict_row)


@app.on_event("startup")
def create_table() -> None:
    """启动时建好任务表，表已存在时不做任何改动。"""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                """
                CREATE TABLE IF NOT EXISTS tasks (
                    id SERIAL PRIMARY KEY,
                    title TEXT NOT NULL,
                    status TEXT NOT NULL DEFAULT 'todo',
                    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
                )
                """
            )


@app.get("/healthz")
def healthz() -> dict:
    """存活检查接口：只检查进程本身，不依赖数据库与缓存。"""
    return {"status": "ok"}


@app.get("/readyz")
def readyz() -> dict:
    """就绪检查接口：数据库连通才返回成功。"""
    try:
        with get_connection() as conn:
            with conn.cursor() as cur:
                cur.execute("SELECT 1")
    except Exception as exc:  # noqa: BLE001 - 就绪失败要返回 503 而不是抛出异常
        raise HTTPException(status_code=503, detail=f"database not ready: {exc}") from exc
    return {"status": "ready"}


@app.get("/tasks")
def list_tasks() -> list:
    """列出全部任务，按创建时间倒序排列。"""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute("SELECT id, title, status FROM tasks ORDER BY id DESC")
            return cur.fetchall()


@app.post("/tasks", status_code=201)
def create_task(task: TaskCreate) -> dict:
    """创建一个任务，返回新任务的完整记录。"""
    with get_connection() as conn:
        with conn.cursor() as cur:
            cur.execute(
                "INSERT INTO tasks (title, status) VALUES (%s, %s) "
                "RETURNING id, title, status",
                (task.title, task.status),
            )
            return cur.fetchone()


@app.get("/stats")
def stats() -> dict:
    """访问统计：Redis 计数器加一并返回累计值。

    Redis 不可用时返回空统计，调用方按缓存缺失处理。
    """
    try:
        client = redis.Redis.from_url(REDIS_URL, socket_connect_timeout=2)
        visits = client.incr("taskboard:visits")
        return {"visits": visits}
    except redis.RedisError:
        return {"visits": None}
