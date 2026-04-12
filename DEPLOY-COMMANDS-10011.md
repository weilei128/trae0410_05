# Docker 部署命令手册 (端口 10011)

## ========== 一、部署前准备 ==========

### 1.1 本地打包前端
```bash
cd frontend
npm install
npm run build
cd ..
```

### 1.2 本地打包后端
```bash
cd backend
mvn clean package -DskipTests
cd ..
```

## ========== 二、上传文件到服务器 ==========

```bash
# 创建服务器部署目录并清理旧文件
ssh root@49.235.161.106 "mkdir -p /deploy-10011 && rm -rf /deploy-10011/*"

# 上传必要文件
scp backend/target/*.jar root@49.235.161.106:/deploy-10011/
scp -r frontend/dist root@49.235.161.106:/deploy-10011/
scp Dockerfile-10011 root@49.235.161.106:/deploy-10011/
scp nginx-10011.conf root@49.235.161.106:/deploy-10011/
```

## ========== 三、服务器端部署命令 ==========
### 先登录服务器：
```bash
ssh root@49.235.161.106
cd /deploy-10011
```

### 3.1 清理旧资源（仅操作10011端口相关）
```bash
# 停止并删除旧容器
docker stop container-10011 2>/dev/null || true
docker rm container-10011 2>/dev/null || true

# 删除旧镜像
docker rmi image-10011 2>/dev/null || true

# 清理占用端口的进程（可选）
kill -9 $(lsof -t -i:10011) 2>/dev/null || true

# 创建数据持久化目录
mkdir -p /data-10011
```

### 3.2 构建Docker镜像
```bash
docker build -f Dockerfile-10011 -t image-10011 .
```

### 3.3 启动容器
```bash
docker run -d \
    --name container-10011 \
    --restart=always \
    -p 10011:80 \
    -v /data-10011:/data-10011 \
    image-10011
```

## ========== 四、容器管理命令 ==========

### 查看容器状态
```bash
docker ps | grep container-10011
```

### 查看日志
```bash
# 实时查看日志
docker logs -f container-10011

# 查看最后100行日志
docker logs --tail 100 container-10011
```

### 停止容器
```bash
docker stop container-10011
```

### 启动容器
```bash
docker start container-10011
```

### 重启容器
```bash
docker restart container-10011
```

### 进入容器内部
```bash
docker exec -it container-10011 /bin/sh
```

### 删除容器（停止后才能删除）
```bash
docker rm container-10011
```

## ========== 五、验证部署 ==========

### 5.1 检查容器是否运行
```bash
docker ps
```

### 5.2 测试前端访问
```bash
curl http://localhost:10011
```

### 5.3 测试后端API
```bash
curl http://localhost:10011/api/users
```

## ========== 六、访问地址 ==========
- 前端页面: http://49.235.161.106:10011
- 后端API: http://49.235.161.106:10011/api/users

## ========== 七、数据持久化说明 ==========
- 数据目录: /data-10011 (宿主机)
- 容器内目录: /data-10011
- 该目录下的所有数据不会因容器删除重建而丢失
