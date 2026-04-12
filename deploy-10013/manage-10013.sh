#!/bin/bash
# ============================================
# 容器管理脚本 for Port 10013 Instance
# ============================================

PORT=10013
IMAGE_NAME="user-management-10013"
CONTAINER_NAME="container-10013"
DATA_DIR="/opt/data-10013"

case "$1" in
    start)
        echo "启动容器 ${CONTAINER_NAME}..."
        docker start ${CONTAINER_NAME}
        ;;
    stop)
        echo "停止容器 ${CONTAINER_NAME}..."
        docker stop ${CONTAINER_NAME}
        ;;
    restart)
        echo "重启容器 ${CONTAINER_NAME}..."
        docker restart ${CONTAINER_NAME}
        ;;
    status)
        echo "容器状态:"
        docker ps -a | grep ${CONTAINER_NAME} || echo "容器不存在"
        ;;
    logs)
        echo "查看容器日志 (实时):"
        docker logs -f ${CONTAINER_NAME}
        ;;
    logs-tail)
        echo "查看容器日志 (最后 100 行):"
        docker logs --tail 100 ${CONTAINER_NAME}
        ;;
    shell)
        echo "进入容器 Shell:"
        docker exec -it ${CONTAINER_NAME} /bin/sh
        ;;
    clean)
        echo "清理本端口所有资源..."
        docker stop ${CONTAINER_NAME} 2>/dev/null || true
        docker rm ${CONTAINER_NAME} 2>/dev/null || true
        docker rmi ${IMAGE_NAME}:latest 2>/dev/null || true
        echo "✅ 清理完成"
        ;;
    *)
        echo "=========================================="
        echo "容器管理脚本 - 端口 ${PORT}"
        echo "=========================================="
        echo "用法: $0 {start|stop|restart|status|logs|logs-tail|shell|clean}"
        echo ""
        echo "命令说明:"
        echo "  start      - 启动容器"
        echo "  stop       - 停止容器"
        echo "  restart    - 重启容器"
        echo "  status     - 查看容器状态"
        echo "  logs       - 查看实时日志"
        echo "  logs-tail  - 查看最后 100 行日志"
        echo "  shell      - 进入容器 Shell"
        echo "  clean      - 清理本端口所有资源（容器+镜像）"
        echo "=========================================="
        ;;
esac
