# taskboard 应用服务镜像。
# 多阶段构建：构建阶段安装依赖，运行阶段只保留运行必需的文件。
FROM python:3.12-slim AS builder

WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-slim

# 非 root 用户运行应用服务，降低容器逃逸后的影响范围。
RUN useradd --create-home --uid 10001 app
WORKDIR /app
COPY --from=builder /install /usr/local
COPY main.py .

USER 10001
EXPOSE 8000
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
