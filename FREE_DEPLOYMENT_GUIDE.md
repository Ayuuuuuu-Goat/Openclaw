# OpenClaw 免费部署方案（无需信用卡）

## 方案对比

| 平台 | 需要信用卡 | 免费资源 | 适合度 | 难度 |
|------|----------|---------|--------|------|
| Railway.app | ❌ 否 | $5/月额度 | ⭐⭐⭐⭐⭐ | 简单 |
| Render.com | ❌ 否 | 750h/月 | ⭐⭐⭐⭐ | 简单 |
| Fly.io | ❌ 否 | 有限免费 | ⭐⭐⭐ | 中等 |
| Oracle Cloud | ⚠️ 部分地区 | 永久免费VM | ⭐⭐⭐⭐⭐ | 中等 |
| 国内云（试用）| ❌ 否 | 1-3个月 | ⭐⭐⭐ | 简单 |

---

## 方案 1：Railway.app（推荐 ⭐⭐⭐⭐⭐）

**完全免费，只需 GitHub 账号**

### 优点
- ✅ 无需信用卡
- ✅ 每月 $5 免费额度（约 500 小时运行时间）
- ✅ 自动 HTTPS 域名
- ✅ 支持 Docker
- ✅ 简单易用

### 限制
- ⚠️ 免费额度用完后服务会暂停
- ⚠️ 适合中小流量

### 部署步骤

#### 1. 注册 Railway
1. 访问 https://railway.app
2. 点击 "Start a New Project"
3. 使用 GitHub 账号登录（必须有 GitHub 账号）

#### 2. 部署方式 A：从 GitHub 仓库部署

```bash
# 在本地创建 GitHub 仓库
cd /Users/goat/Desktop/code/OpenClaw-Docker-CN-IM
git add .
git commit -m "Initial commit"

# 创建 GitHub 仓库并推送
# 访问 https://github.com/new 创建新仓库
git remote add origin https://github.com/你的用户名/openclaw-docker.git
git push -u origin main
```

在 Railway 中：
1. 选择 "Deploy from GitHub repo"
2. 授权 Railway 访问你的 GitHub
3. 选择你的仓库
4. Railway 会自动检测 Dockerfile 并部署

#### 3. 配置环境变量

在 Railway 项目中：
1. 点击项目 → Variables
2. 添加所有环境变量（从你的 .env 文件复制）：

```
SYNC_MODEL_CONFIG=true
MODEL_ID=你的模型ID
BASE_URL=http://你的API地址/v1
API_KEY=你的API密钥
API_PROTOCOL=openai-completions
CONTEXT_WINDOW=200000
MAX_TOKENS=8192
OPENCLAW_GATEWAY_TOKEN=你的网关Token
OPENCLAW_GATEWAY_BIND=0.0.0.0
OPENCLAW_GATEWAY_PORT=18789
OPENCLAW_BRIDGE_PORT=18790
OPENCLAW_GATEWAY_MODE=local
OPENCLAW_GATEWAY_ALLOWED_ORIGINS=*
OPENCLAW_GATEWAY_ALLOW_INSECURE_AUTH=true
OPENCLAW_PLUGINS_ENABLED=true
WORKSPACE=/home/node/.openclaw/workspace
OPENCLAW_DATA_DIR=/home/node/.openclaw
```

#### 4. 配置持久化存储

Railway 需要配置 Volume：
1. 在项目设置中找到 "Volumes"
2. 添加挂载点：`/home/node/.openclaw`

#### 5. 获取访问地址

Railway 会自动分配域名，格式如：
```
https://你的项目名.up.railway.app
```

端口会自动映射到 HTTPS。

---

## 方案 2：Render.com

**免费 750 小时/月，只需邮箱**

### 优点
- ✅ 无需信用卡
- ✅ 750 小时/月免费（单实例够用一整月）
- ✅ 自动 HTTPS
- ✅ 支持 Docker

### 限制
- ⚠️ 15 分钟无活动会自动休眠
- ⚠️ 冷启动需要等待

### 部署步骤

1. 访问 https://render.com
2. 使用 GitHub 或邮箱注册
3. 创建新的 "Web Service"
4. 选择 "Deploy an existing image from a registry"
5. 使用镜像：`justlikemaki/openclaw-docker-cn-im:latest`
6. 配置环境变量（同上）
7. 设置健康检查路径（如果有）

**注意**：免费版会在 15 分钟无请求后休眠，下次访问需要等待启动。

---

## 方案 3：Oracle Cloud（可能需要信用卡）

**永久免费，但部分地区需要验证**

### 免费资源（永久）
- ✅ 2 个 AMD VM（1/8 OCPU，1 GB RAM）
- ✅ 4 个 ARM VM（最多 4 核 24 GB RAM）
- ✅ 200 GB 存储

### 注册试试看
1. 访问 https://www.oracle.com/cloud/free/
2. 选择"开始免费使用"
3. 填写信息（某些地区可能不需要信用卡）

如果注册成功，部署方式类似 Google Cloud。

---

## 方案 4：国内云服务免费试用

### 腾讯云（学生/新用户）
- 无需信用卡
- 提供免费试用或学生优惠
- https://cloud.tencent.com/act/free

### 阿里云（新用户试用）
- 无需信用卡
- 提供免费试用机器
- https://free.aliyun.com/

### 华为云（免费试用）
- 无需信用卡
- 新用户试用
- https://activity.huaweicloud.com/free_test/

**部署方式**：
1. 注册账号（需实名认证）
2. 领取免费试用云服务器
3. 按照 GCP_DEPLOYMENT_GUIDE.md 中的 VM 部署步骤操作

---

## 方案 5：本地公网访问（最简单）

如果只是临时使用或测试，可以用内网穿透：

### 使用 Cloudflare Tunnel（完全免费）

```bash
# 在本地安装 cloudflared
brew install cloudflared

# 登录 Cloudflare
cloudflared tunnel login

# 创建隧道
cloudflared tunnel create openclaw

# 配置隧道
cat > ~/.cloudflared/config.yml << EOF
tunnel: openclaw
credentials-file: /Users/goat/.cloudflared/你的隧道ID.json

ingress:
  - hostname: openclaw.你的域名.com
    service: http://localhost:18789
  - service: http_status:404
EOF

# 添加 DNS 记录（在 Cloudflare 控制台）

# 运行隧道
cloudflared tunnel run openclaw
```

**优点**：
- ✅ 完全免费
- ✅ 自动 HTTPS
- ✅ 本地运行，性能最好

**缺点**：
- ❌ 需要本地电脑一直开机
- ❌ 需要有域名（可用 Cloudflare 免费域名）

---

## 我的推荐

根据你的情况，建议按顺序尝试：

### 第一选择：Railway.app
- **为什么**：最简单，免费额度够用，无需信用卡
- **注意**：需要有 GitHub 账号

### 第二选择：国内云（腾讯云/阿里云）
- **为什么**：国内访问快，免费试用
- **注意**：需要实名认证

### 第三选择：本地 + Cloudflare Tunnel
- **为什么**：完全免费，性能最好
- **注意**：电脑需要一直开机

---

## 快速开始 - Railway 部署脚本

我可以帮你准备 Railway 部署所需的配置文件。需要吗？

---

## 常见问题

### Q: Railway 的 $5 额度够用吗？
A: 够用。按 e2-micro 级别计算，约 500 小时/月，够一个实例全月运行。

### Q: Render 的休眠怎么解决？
A: 可以用外部服务定时 ping（如 UptimeRobot），但会消耗额外流量。

### Q: 国内云试用到期后怎么办？
A: 可以换其他云服务商继续试用，或付费（一般几十元/月）。

### Q: 数据会丢失吗？
A: Railway/Render 需要配置 Volume 才能持久化。建议定期备份到本地。

---

需要我帮你配置具体哪个方案？
