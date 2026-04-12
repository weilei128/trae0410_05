#!/bin/bash
PORT=10011
SERVER_IP=49.235.161.106

echo "===================== 开始部署端口 ${PORT} ====================="

echo "1. 清理本地旧文件"
rm -rf dist
rm -rf backend/target/*.jar

echo "2. 本地打包前端"
cd frontend
npm install
npm run build
cd ..

echo "3. 打包后端Jar"
cd backend
mvn clean package -DskipTests
cd ..

echo "4. 上传文件到服务器 /deploy-${PORT}/ 目录"
ssh root@${SERVER_IP} "mkdir -p /deploy-${PORT} && rm -rf /deploy-${PORT}/*"
scp -r backend/target/*.jar root@${SERVER_IP}:/deploy-${PORT}/
scp -r frontend/dist root@${SERVER_IP}:/deploy-${PORT}/
scp Dockerfile-${PORT} root@${SERVER_IP}:/deploy-${PORT}/
scp nginx-${PORT}.conf root@${SERVER_IP}:/deploy-${PORT}/

echo "5. 服务器端部署执行"
ssh root@${SERVER_IP} << EOF
    cd /deploy-${PORT}
    
    echo "5.1 停止并删除旧容器（仅端口 ${PORT}）"
    docker stop container-${PORT} 2>/dev/null || true
    docker rm container-${PORT} 2>/dev/null || true
    
    echo "5.2 删除旧镜像"
    docker rmi image-${PORT} 2>/dev/null || true
    
    echo "5.3 清理占用 ${PORT} 端口的进程"
    kill -9 \$(lsof -t -i:${PORT}) 2>/dev/null || true
    
    echo "5.4 创建数据目录（持久化）"
    mkdir -p /data-${PORT}
    
    echo "5.5 构建Docker镜像"
    docker build -f Dockerfile-${PORT} -t image-${PORT} .
    
    echo "5.6 启动容器，端口映射 ${PORT}:80，挂载数据目录"
    docker run -d \\
        --name container-${PORT} \\
        --restart=always \\
        -p ${PORT}:80 \\
        -v /data-${PORT}:/data-${PORT} \\
        image-${PORT}
    
    echo "5.7 等待3秒后检查容器状态"
    sleep 3
    docker ps | grep container-${PORT}
EOF

echo "===================== 部署完成 ====================="
echo "访问地址: http://${SERVER_IP}:${PORT}"
echo "查看日志命令: ssh root@${SERVER_IP} docker logs -f container-${PORT}"
