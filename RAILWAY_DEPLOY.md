# OpenClaw 部署到 Railway 教程

## 前置要求

✅ 只需要一个 **GitHub 账号**（免费）
❌ 不需要信用卡
⏱️ 预计时间：**5-10 分钟**

---

## 第一步：准备 GitHub 仓库

### 1. 确保你的项目已经是 Git 仓库

在项目目录下运行：

```bash
cd /Users/goat/Desktop/code/OpenClaw-Docker-CN-IM

# 检查 git 状态
git status
```

### 2. 添加并提交所有文件

```bash
# 添加新文件
git add railway.json railway.toml .env.railway RAILWAY_DEPLOY.md FREE_DEPLOYMENT_GUIDE.md GCP_DEPLOYMENT_GUIDE.md

# 提交
git commit -m "Add Railway deployment config"
```

### 3. 创建 GitHub 仓库并推送

#### 方式 A：使用 GitHub CLI（推荐）

```bash
# 安装 GitHub CLI（如果还没有）
brew install gh

# 登录 GitHub
gh auth login

# 创建仓库并推送
gh repo create openclaw-docker --private --source=. --remote=origin --push
```

#### 方式 B：手动创建

1. 访问 https://github.com/new
2. 仓库名称：`openclaw-docker`
3. 选择 **Private**（私有仓库，保护你的配置）
4. 点击"Create repository"
5. 在本地推送：

```bash
git remote add origin https://github.com/你的用户名/openclaw-docker.git
git branch -M main
git push -u origin main
```

---

## 第二步：部署到 Railway

### 1. 注册 Railway 账号

1. 访问 https://railway.app
2. 点击 **"Start a New Project"**
3. 选择 **"Login with GitHub"**
4. 授权 Railway 访问你的 GitHub

### 2. 创建新项目

1. 点击 **"New Project"**
2. 选择 **"Deploy from GitHub repo"**
3. 选择你刚才创建的 `openclaw-docker` 仓库
4. Railway 会自动检测到 Dockerfile 并开始构建

### 3. 配置环境变量

构建完成后：

1. 在 Railway 项目页面，点击你的服务
2. 切换到 **"Variables"** 标签
3. 点击 **"Raw Editor"**
4. 打开本地的 `.env` 文件，复制所有内容
5. 粘贴到 Railway 的编辑器中
6. 修改以下关键配置：

```bash
# 必须修改的配置
MODEL_ID=你的实际模型ID
BASE_URL=你的实际API地址
API_KEY=你的实际API密钥
OPENCLAW_GATEWAY_TOKEN=设置一个强密码

# Railway 特定配置（必须添加）
PORT=18789
OPENCLAW_GATEWAY_BIND=0.0.0.0
```

7. 点击 **"Update Variables"**

### 4. 添加持久化存储（重要）

为了保存数据：

1. 在服务页面，切换到 **"Volumes"** 标签
2. 点击 **"New Volume"**
3. 挂载路径：`/home/node/.openclaw`
4. 点击 **"Add"**

### 5. 配置端口

1. 切换到 **"Settings"** 标签
2. 找到 **"Networking"** 部分
3. 点击 **"Generate Domain"**（Railway 会自动生成一个公共域名）
4. 记录这个域名，例如：`openclaw-production.up.railway.app`

### 6. 重新部署

修改配置后需要重新部署：

1. 切换到 **"Deployments"** 标签
2. 点击最新的部署
3. 点击右上角的 **"Redeploy"**

---

## 第三步：访问服务

部署完成后，你会得到一个域名，例如：

```
https://openclaw-production.up.railway.app
```

### 测试连接

Railway 会自动处理 HTTPS，你可以通过以下方式访问：

- API 端点：`https://你的域名.up.railway.app`
- Bridge 端口：Railway 只暴露一个端口，18790 需要通过内部访问

### 在客户端配置

```json
{
  "gateway": "https://你的域名.up.railway.app",
  "token": "你设置的OPENCLAW_GATEWAY_TOKEN"
}
```

---

## 第四步：监控和管理

### 查看日志

1. 在 Railway 项目页面，点击你的服务
2. 切换到 **"Logs"** 标签
3. 实时查看服务日志

### 查看资源使用

1. 切换到 **"Metrics"** 标签
2. 查看 CPU、内存、网络使用情况
3. 监控免费额度消耗

### 重启服务

1. 切换到 **"Settings"** 标签
2. 找到 **"Service"** 部分
3. 点击 **"Restart"**

---

## 免费额度说明

### Railway 免费计划包括：

- ✅ **$5/月** 免费额度
- ✅ 约 **500 小时/月** 运行时间（足够单实例全月运行）
- ✅ **100 GB** 出站流量
- ✅ **自动 HTTPS** 域名

### 额度用完后：

- 服务会自动暂停
- 不会产生费用
- 可以升级到付费计划（$5/月起）

### 优化建议：

如果额度不够用，可以：
1. 使用 Railway 的 **Sleep on Idle** 功能（无活动时休眠）
2. 限制并发请求数
3. 优化日志输出（减少日志量）

---

## 更新部署

### 方式 1：推送代码自动部署

```bash
# 修改代码后
git add .
git commit -m "Update configuration"
git push

# Railway 会自动检测并重新部署
```

### 方式 2：手动重新部署

在 Railway 项目页面：
1. 切换到 "Deployments"
2. 点击 "Redeploy"

---

## 常见问题

### Q1: 构建失败怎么办？

检查日志中的错误信息：
- 如果是 Dockerfile 问题，检查 Dockerfile 语法
- 如果是依赖问题，检查网络连接

### Q2: 服务启动失败？

检查环境变量：
- 确保所有必需的变量都已配置
- 检查 API_KEY 等敏感信息是否正确

### Q3: 无法访问服务？

1. 检查服务是否正在运行（Deployments 标签）
2. 检查日志是否有错误
3. 确认域名已生成（Settings → Networking）

### Q4: 数据丢失了？

确保已添加 Volume：
- Settings → Volumes → 检查是否挂载了 `/home/node/.openclaw`

### Q5: 端口 18790 如何访问？

Railway 免费计划只暴露一个端口。如果需要多个端口：
- 升级到 Pro 计划
- 或使用单一入口，内部路由

---

## 备份数据

### 从 Railway 下载数据

Railway 暂不支持直接下载 Volume 数据，建议：

1. **定期导出配置**：
   - 复制环境变量到本地
   - 备份 `.env` 文件

2. **使用外部存储**：
   - 配置到云存储（S3/GCS）
   - 定期同步到本地

---

## 成本预估

### 免费使用（推荐）

- 单实例全月运行
- 适合个人使用或小团队
- 成本：**$0/月**

### 如需升级（可选）

- Pro 计划：$5/月起
- 无限额度
- 更多功能（多端口、自定义域名等）

---

## 下一步

✅ 部署完成后，你可以：

1. **配置自定义域名**（需要 Pro 计划）
2. **设置 Webhook**（自动通知部署状态）
3. **添加团队成员**（协作管理）
4. **监控服务健康**（设置告警）

---

## 需要帮助？

- Railway 文档：https://docs.railway.app
- Railway 社区：https://discord.gg/railway
- 或者问我 😊

---

🎉 恭喜！你的 OpenClaw 现在运行在 Railway 上了！
