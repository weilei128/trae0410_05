#!/bin/bash

PORT=10012
IMAGE_NAME="app-10012"
CONTAINER_NAME="container-10012"
DATA_DIR="/data/app-10012"
PROJECT_DIR="/opt/app-10012"

echo "=========================================="
echo "开始部署端口 ${PORT} 的应用"
echo "=========================================="

echo "[1/6] 清理旧容器..."
if docker ps -a --format '{{.Names}}' | grep -q "^${CONTAINER_NAME}$"; then
    echo "停止并删除旧容器: ${CONTAINER_NAME}"
    docker stop ${CONTAINER_NAME} 2>/dev/null
    docker rm ${CONTAINER_NAME} 2>/dev/null
else
    echo "未发现旧容器: ${CONTAINER_NAME}"
fi

echo "[2/6] 清理旧镜像..."
if docker images --format '{{.Repository}}' | grep -q "^${IMAGE_NAME}$"; then
    echo "删除旧镜像: ${IMAGE_NAME}"
    docker rmi ${IMAGE_NAME} 2>/dev/null
else
    echo "未发现旧镜像: ${IMAGE_NAME}"
fi

echo "[3/6] 清理占用端口 ${PORT} 的进程..."
PID=$(netstat -tlnp 2>/dev/null | grep ":${PORT} " | awk '{print $7}' | cut -d'/' -f1)
if [ -n "$PID" ]; then
    echo "发现占用端口 ${PORT} 的进程 PID: ${PID}"
    kill -9 $PID 2>/dev/null
    echo "已终止进程 ${PID}"
else
    echo "端口 ${PORT} 未被占用"
fi

echo "[4/6] 创建数据目录..."
mkdir -p ${DATA_DIR}
mkdir -p ${PROJECT_DIR}
echo "数据目录: ${DATA_DIR}"
echo "项目目录: ${PROJECT_DIR}"

echo "[5/6] 构建新镜像..."
cd ${PROJECT_DIR}
docker build -t ${IMAGE_NAME} -f Dockerfile-${PORT} .

echo "[6/6] 启动容器..."
docker run -d \
    --name ${CONTAINER_NAME} \
    -p ${PORT}:80 \
    -v ${DATA_DIR}:/app/data-10012 \
    --restart unless-stopped \
    ${IMAGE_NAME}

echo "=========================================="
echo "部署完成!"
echo "=========================================="
echo "容器名称: ${CONTAINER_NAME}"
echo "镜像名称: ${IMAGE_NAME}"
echo "访问地址: http://49.235.161.106:${PORT}"
echo "数据目录: ${DATA_DIR}"
echo ""
echo "常用命令:"
echo "  查看日志:   docker logs ${CONTAINER_NAME}"
echo "  实时日志:   docker logs -f ${CONTAINER_NAME}"
echo "  停止容器:   docker stop ${CONTAINER_NAME}"
echo "  启动容器:   docker start ${CONTAINER_NAME}"
echo "  重启容器:   docker restart ${CONTAINER_NAME}"
echo "  进入容器:   docker exec -it ${CONTAINER_NAME} sh"
echo "=========================================="
