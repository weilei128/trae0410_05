$PORT = "10011"
$SERVER_IP = "49.235.161.106"

Write-Host "===================== 开始部署端口 $PORT =====================" -ForegroundColor Green

Write-Host "1. 本地打包前端" -ForegroundColor Yellow
Set-Location frontend
npm install
npm run build
Set-Location ..

Write-Host "2. 打包后端Jar" -ForegroundColor Yellow
Set-Location backend
mvn clean package -DskipTests
Set-Location ..

Write-Host "3. 上传文件到服务器 /deploy-$PORT/ 目录" -ForegroundColor Yellow
ssh root@$SERVER_IP "mkdir -p /deploy-$PORT && rm -rf /deploy-$PORT/*"
scp backend/target/*.jar root@${SERVER_IP}:/deploy-$PORT/
scp -r frontend/dist root@${SERVER_IP}:/deploy-$PORT/
scp Dockerfile-$PORT root@${SERVER_IP}:/deploy-$PORT/
scp nginx-$PORT.conf root@${SERVER_IP}:/deploy-$PORT/

Write-Host "4. 服务器端部署执行" -ForegroundColor Yellow
ssh root@$SERVER_IP @"
    cd /deploy-$PORT
    
    echo "4.1 停止并删除旧容器（仅端口 $PORT）"
    docker stop container-$PORT 2>/dev/null || true
    docker rm container-$PORT 2>/dev/null || true
    
    echo "4.2 删除旧镜像"
    docker rmi image-$PORT 2>/dev/null || true
    
    echo "4.3 清理占用 $PORT 端口的进程"
    kill -9 \\\$(lsof -t -i:$PORT) 2>/dev/null || true
    
    echo "4.4 创建数据目录（持久化）"
    mkdir -p /data-$PORT
    
    echo "4.5 构建Docker镜像"
    docker build -f Dockerfile-$PORT -t image-$PORT .
    
    echo "4.6 启动容器，端口映射 $PORT:80，挂载数据目录"
    docker run -d \
        --name container-$PORT \
        --restart=always \
        -p $PORT:80 \
        -v /data-$PORT:/data-$PORT \
        image-$PORT
    
    echo "4.7 等待3秒后检查容器状态"
    sleep 3
    docker ps | grep container-$PORT
"@

Write-Host "===================== 部署完成 =====================" -ForegroundColor Green
Write-Host "访问地址: http://$SERVER_IP`:$PORT" -ForegroundColor Cyan
Write-Host "查看日志命令: ssh root@$SERVER_IP docker logs -f container-$PORT" -ForegroundColor Cyan
