# OpenClaw 部署到 Google Cloud 指南

## 一、准备 Google Cloud 账号（免费）

### 1. 注册 Google Cloud
1. 访问 https://cloud.google.com/free
2. 点击"开始免费使用"
3. 登录 Google 账号（或创建新账号）
4. 填写信用卡信息（仅用于验证，不会自动扣费）
5. 获得 **$300 试用额度**（90天有效）

### 2. 创建项目
1. 访问 https://console.cloud.google.com
2. 点击顶部项目选择器 → "新建项目"
3. 项目名称：`openclaw-project`
4. 点击"创建"

## 二、创建虚拟机（永久免费）

### 1. 创建 e2-micro VM 实例
在 Google Cloud Console 中：

1. 导航到 **Compute Engine** → **VM 实例**
2. 点击"创建实例"
3. 配置如下：

```
名称: openclaw-vm
区域: us-west1 (俄勒冈) 或 us-central1 (爱荷华) 或 us-east1 (南卡罗来纳)
      ⚠️ 必须选这三个区域之一才能享受永久免费
分区: 任意可用分区
机器配置:
  - 系列: E2
  - 机器类型: e2-micro (2 vCPU, 1 GB 内存) ✅ 永久免费
启动磁盘:
  - 操作系统: Ubuntu
  - 版本: Ubuntu 22.04 LTS
  - 磁盘类型: 标准永久性磁盘
  - 大小: 30 GB ✅ 永久免费（最高30GB）
防火墙:
  - ✅ 允许 HTTP 流量
  - ✅ 允许 HTTPS 流量
```

4. 点击"创建"

### 2. 配置防火墙规则
为了访问 OpenClaw 端口 18789 和 18790：

1. 导航到 **VPC 网络** → **防火墙**
2. 点击"创建防火墙规则"
3. 配置：

```
名称: allow-openclaw-ports
目标: 网络中的所有实例
来源 IP 范围: 0.0.0.0/0 （或限制为你的 IP）
协议和端口:
  - ✅ tcp: 18789,18790
```

4. 点击"创建"

## 三、在 VM 上部署 OpenClaw

### 1. 连接到 VM
在 VM 实例列表中，点击 **SSH** 按钮（会在浏览器中打开终端）

### 2. 安装 Docker
```bash
# 更新系统
sudo apt-get update
sudo apt-get upgrade -y

# 安装 Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 将当前用户加入 docker 组
sudo usermod -aG docker $USER

# 安装 Docker Compose
sudo apt-get install docker-compose-plugin -y

# 重新登录以应用组权限
exit
```

重新点击 SSH 连接

### 3. 部署 OpenClaw

```bash
# 创建项目目录
mkdir -p ~/openclaw && cd ~/openclaw

# 创建 docker-compose.yml
cat > docker-compose.yml << 'EOF'
version: '3.8'

services:
  openclaw-gateway:
    container_name: openclaw-gateway
    image: justlikemaki/openclaw-docker-cn-im:latest
    cap_add:
      - CHOWN
      - SETUID
      - SETGID
      - DAC_OVERRIDE
    user: 0:0
    environment:
      TZ: Asia/Shanghai
      HOME: /home/node
      TERM: xterm-256color
      SYNC_MODEL_CONFIG: ${SYNC_MODEL_CONFIG}
      MODEL_ID: ${MODEL_ID}
      IMAGE_MODEL_ID: ${IMAGE_MODEL_ID}
      BASE_URL: ${BASE_URL}
      API_KEY: ${API_KEY}
      API_PROTOCOL: ${API_PROTOCOL}
      CONTEXT_WINDOW: ${CONTEXT_WINDOW}
      MAX_TOKENS: ${MAX_TOKENS}
      TELEGRAM_BOT_TOKEN: ${TELEGRAM_BOT_TOKEN}
      FEISHU_APP_ID: ${FEISHU_APP_ID}
      FEISHU_APP_SECRET: ${FEISHU_APP_SECRET}
      DINGTALK_CLIENT_ID: ${DINGTALK_CLIENT_ID}
      DINGTALK_CLIENT_SECRET: ${DINGTALK_CLIENT_SECRET}
      DINGTALK_ROBOT_CODE: ${DINGTALK_ROBOT_CODE}
      DINGTALK_CORP_ID: ${DINGTALK_CORP_ID}
      DINGTALK_AGENT_ID: ${DINGTALK_AGENT_ID}
      QQBOT_APP_ID: ${QQBOT_APP_ID}
      QQBOT_CLIENT_SECRET: ${QQBOT_CLIENT_SECRET}
      WECOM_TOKEN: ${WECOM_TOKEN}
      WECOM_ENCODING_AES_KEY: ${WECOM_ENCODING_AES_KEY}
      WORKSPACE: ${WORKSPACE}
      OPENCLAW_GATEWAY_TOKEN: ${OPENCLAW_GATEWAY_TOKEN}
      OPENCLAW_GATEWAY_BIND: ${OPENCLAW_GATEWAY_BIND}
      OPENCLAW_GATEWAY_PORT: ${OPENCLAW_GATEWAY_PORT}
      OPENCLAW_BRIDGE_PORT: ${OPENCLAW_BRIDGE_PORT}
      OPENCLAW_GATEWAY_MODE: ${OPENCLAW_GATEWAY_MODE}
      OPENCLAW_GATEWAY_ALLOWED_ORIGINS: ${OPENCLAW_GATEWAY_ALLOWED_ORIGINS}
      OPENCLAW_GATEWAY_ALLOW_INSECURE_AUTH: ${OPENCLAW_GATEWAY_ALLOW_INSECURE_AUTH}
      OPENCLAW_GATEWAY_DANGEROUSLY_DISABLE_DEVICE_AUTH: ${OPENCLAW_GATEWAY_DANGEROUSLY_DISABLE_DEVICE_AUTH}
      OPENCLAW_PLUGINS_ENABLED: ${OPENCLAW_PLUGINS_ENABLED}
    volumes:
      - ${OPENCLAW_DATA_DIR}:/home/node/.openclaw
      - /home/node/.openclaw/extensions
    ports:
      - "${OPENCLAW_GATEWAY_PORT}:18789"
      - "${OPENCLAW_BRIDGE_PORT}:18790"
    init: true
    restart: unless-stopped
EOF

# 创建 .env 配置文件
cat > .env << 'EOF'
# 替换为你的实际配置
OPENCLAW_IMAGE=justlikemaki/openclaw-docker-cn-im:latest
SYNC_MODEL_CONFIG=true

# 模型配置 - 请修改这些值
MODEL_ID=你的模型ID
BASE_URL=http://你的API地址/v1
API_KEY=你的API密钥
API_PROTOCOL=openai-completions
CONTEXT_WINDOW=200000
MAX_TOKENS=8192
IMAGE_MODEL_ID=

# 机器人配置（可选）
TELEGRAM_BOT_TOKEN=
FEISHU_APP_ID=
FEISHU_APP_SECRET=
DINGTALK_CLIENT_ID=
DINGTALK_CLIENT_SECRET=
DINGTALK_ROBOT_CODE=
DINGTALK_CORP_ID=
DINGTALK_AGENT_ID=
QQBOT_APP_ID=
QQBOT_CLIENT_SECRET=
WECOM_TOKEN=
WECOM_ENCODING_AES_KEY=

# 工作空间配置
WORKSPACE=/home/node/.openclaw/workspace
OPENCLAW_DATA_DIR=~/.openclaw

# Gateway 配置
OPENCLAW_GATEWAY_TOKEN=你的网关Token
OPENCLAW_GATEWAY_BIND=0.0.0.0
OPENCLAW_GATEWAY_PORT=18789
OPENCLAW_BRIDGE_PORT=18790
OPENCLAW_GATEWAY_MODE=local
OPENCLAW_GATEWAY_ALLOWED_ORIGINS=*
OPENCLAW_GATEWAY_ALLOW_INSECURE_AUTH=true
OPENCLAW_GATEWAY_DANGEROUSLY_DISABLE_DEVICE_AUTH=false
OPENCLAW_PLUGINS_ENABLED=true
EOF

# 编辑 .env 文件，填入你的实际配置
nano .env
```

### 4. 启动服务

```bash
# 创建数据目录
mkdir -p ~/.openclaw

# 启动服务
docker compose up -d

# 查看日志
docker compose logs -f
```

### 5. 获取 VM 外部 IP

```bash
# 获取外部 IP 地址
curl -s http://metadata.google.internal/computeMetadata/v1/instance/network-interfaces/0/access-configs/0/external-ip -H "Metadata-Flavor: Google"
```

现在可以通过 `http://外部IP:18789` 访问 OpenClaw 服务

## 四、数据迁移（从本地到云端）

### 方法1: 使用 gcloud CLI（推荐）

在本地电脑上：

```bash
# 安装 gcloud CLI
# macOS:
brew install google-cloud-sdk

# 初始化
gcloud init

# 上传本地数据到 VM
gcloud compute scp --recurse ~/.openclaw/* openclaw-vm:~/openclaw-data/ --zone=us-west1-a

# SSH 到 VM
gcloud compute ssh openclaw-vm --zone=us-west1-a

# 在 VM 上移动数据
mv ~/openclaw-data/* ~/.openclaw/
```

### 方法2: 使用 Docker 导出/导入

在本地：
```bash
# 导出容器卷数据
docker run --rm -v $(pwd)/.openclaw:/data -v $(pwd):/backup alpine tar czf /backup/openclaw-data.tar.gz /data
```

上传到 VM 并导入（在 VM 上）：
```bash
# 解压数据
tar xzf openclaw-data.tar.gz -C ~/.openclaw --strip-components=1
```

### 方法3: 手动复制配置

只复制配置文件（不包括工作空间数据）：

本地：
```bash
# 显示你的 .env 文件内容
cat .env
```

复制内容，然后在 VM 上编辑：
```bash
nano ~/openclaw/.env
# 粘贴配置内容
```

## 五、常用管理命令

```bash
# 查看服务状态
docker compose ps

# 查看日志
docker compose logs -f

# 重启服务
docker compose restart

# 停止服务
docker compose down

# 更新镜像
docker compose pull
docker compose up -d

# 备份数据
tar czf openclaw-backup-$(date +%Y%m%d).tar.gz ~/.openclaw
```

## 六、成本说明

### 永久免费资源（每月）
- ✅ 1 个 e2-micro VM 实例（美国区域）
- ✅ 30 GB 标准永久性磁盘
- ✅ 1 GB 出站流量（北美洲到所有区域目的地，中国和澳大利亚除外）

### 注意事项
1. 必须在 us-west1、us-central1 或 us-east1 区域
2. 超出免费额度会自动扣费
3. 可在 Google Cloud Console 设置预算提醒

## 七、性能优化建议

e2-micro 配置较低（1GB RAM），建议：

1. **限制并发请求**：在 OpenClaw 配置中限制同时处理的请求数
2. **监控内存使用**：
   ```bash
   # 查看内存使用
   free -h
   docker stats
   ```
3. **配置 swap**（如果内存不足）：
   ```bash
   sudo fallocate -l 2G /swapfile
   sudo chmod 600 /swapfile
   sudo mkswap /swapfile
   sudo swapon /swapfile
   ```

## 八、故障排查

### 服务无法访问
```bash
# 检查防火墙
sudo ufw status

# 检查端口监听
sudo netstat -tulpn | grep 18789

# 检查容器状态
docker compose ps
docker compose logs
```

### 内存不足
```bash
# 查看内存使用
free -h

# 清理 Docker
docker system prune -a
```

## 九、安全建议

1. **更改默认 Token**：修改 `.env` 中的 `OPENCLAW_GATEWAY_TOKEN`
2. **限制访问 IP**：修改防火墙规则，只允许特定 IP 访问
3. **使用 HTTPS**：配置 Nginx 反向代理 + Let's Encrypt 证书
4. **定期备份**：设置自动备份脚本

---

完成！你的 OpenClaw 现在运行在 Google Cloud 的永久免费 VM 上了 🎉
