#!/bin/bash
# ============================================
# 部署脚本 for Port 10013 Instance
# ============================================
# 此脚本仅操作带有 10013 标识的资源，不会影响其他端口实例

set -e

PORT=10013
IMAGE_NAME="user-management-10013"
CONTAINER_NAME="container-10013"
DEPLOY_DIR="/opt/deploy-10013"
DATA_DIR="/opt/data-10013"

echo "=========================================="
echo "开始部署端口 ${PORT} 的实例"
echo "=========================================="

# 1. 清理占用端口 10013 的旧进程和容器
echo "[1/7] 清理占用端口 ${PORT} 的旧进程和容器..."

# 停止并删除本端口的旧容器（如果存在）
docker stop ${CONTAINER_NAME} 2>/dev/null || true
docker rm ${CONTAINER_NAME} 2>/dev/null || true

# 杀死占用 10013 端口的进程
if command -v lsof &> /dev/null; then
    PIDS=$(lsof -t -i:${PORT} 2>/dev/null || true)
    if [ -n "$PIDS" ]; then
        echo "  发现占用端口 ${PORT} 的进程: $PIDS，正在终止..."
        kill -9 $PIDS 2>/dev/null || true
    fi
fi

# 2. 清理本端口的旧镜像
echo "[2/7] 清理本端口的旧镜像..."
docker rmi ${IMAGE_NAME}:latest 2>/dev/null || true

# 3. 创建部署目录和数据目录
echo "[3/7] 创建部署目录和数据目录..."
mkdir -p ${DEPLOY_DIR}
mkdir -p ${DATA_DIR}

# 4. 构建 Docker 镜像
echo "[4/7] 构建 Docker 镜像 ${IMAGE_NAME}..."
cd ${DEPLOY_DIR}
docker build -t ${IMAGE_NAME}:latest -f Dockerfile-10013 .

# 5. 运行容器
echo "[5/7] 启动容器 ${CONTAINER_NAME}..."
docker run -d \
    --name ${CONTAINER_NAME} \
    -p ${PORT}:${PORT} \
    -v ${DATA_DIR}:/app/data-10013 \
    --restart unless-stopped \
    ${IMAGE_NAME}:latest

# 6. 等待服务启动
echo "[6/7] 等待服务启动..."
sleep 5

# 7. 检查容器状态
echo "[7/7] 检查容器状态..."
if docker ps | grep -q ${CONTAINER_NAME}; then
    echo "=========================================="
    echo "✅ 部署成功！"
    echo "=========================================="
    echo "容器名称: ${CONTAINER_NAME}"
    echo "镜像名称: ${IMAGE_NAME}:latest"
    echo "访问地址: http://49.235.161.106:${PORT}"
    echo "数据目录: ${DATA_DIR}"
    echo "=========================================="
else
    echo "❌ 部署失败，容器未正常运行"
    docker logs ${CONTAINER_NAME} 2>/dev/null || true
    exit 1
fi
