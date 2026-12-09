# 多阶段构建的 taskboard API 镜像
# 构建方式：docker build -t registry.example.com/taskboard/api:1.4.0 .
# 最终镜像只包含运行需要的文件，不包含构建工具。
FROM registry.example.com/base/python:3.12-slim AS builder
WORKDIR /build
COPY requirements.txt .
RUN pip install --no-cache-dir --user -r requirements.txt

FROM registry.example.com/base/python:3.12-slim
# 创建非 root 用户并升级全部系统包，修复基础镜像发布后新发现的漏洞。
RUN groupadd -r taskboard --gid 10001 && \
    useradd -r -g taskboard --uid 10001 taskboard && \
    apt-get update && \
    apt-get upgrade -y && \
    rm -rf /var/lib/apt/lists/*
COPY --from=builder /root/.local /home/taskboard/.local
COPY --chown=taskboard:taskboard app/ /home/taskboard/app/
USER taskboard
WORKDIR /home/taskboard/app
EXPOSE 8080
CMD ["python", "-m", "taskboard.api"]
