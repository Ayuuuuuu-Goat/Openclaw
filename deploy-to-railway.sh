#!/bin/bash

# OpenClaw Railway 一键部署脚本
# 作者: Claude
# 使用方法: bash deploy-to-railway.sh

set -e

echo "🚀 OpenClaw Railway 部署脚本"
echo "================================"
echo ""

# 检查 git
if ! command -v git &> /dev/null; then
    echo "❌ 错误: 未安装 git"
    echo "请先安装 git: brew install git"
    exit 1
fi

# 检查是否在 git 仓库中
if [ ! -d .git ]; then
    echo "📦 初始化 Git 仓库..."
    git init
    git add .
    git commit -m "Initial commit for Railway deployment"
else
    echo "✅ Git 仓库已存在"
fi

# 检查 GitHub CLI
if ! command -v gh &> /dev/null; then
    echo ""
    echo "⚠️  未安装 GitHub CLI"
    echo ""
    echo "选项 1: 自动安装 (推荐)"
    read -p "是否安装 GitHub CLI? (y/n): " install_gh

    if [ "$install_gh" = "y" ]; then
        echo "📥 安装 GitHub CLI..."
        brew install gh
    else
        echo ""
        echo "选项 2: 手动创建仓库"
        echo "请按以下步骤操作："
        echo "1. 访问 https://github.com/new"
        echo "2. 创建名为 'openclaw-docker' 的私有仓库"
        echo "3. 运行以下命令推送代码："
        echo ""
        echo "   git remote add origin https://github.com/你的用户名/openclaw-docker.git"
        echo "   git branch -M main"
        echo "   git push -u origin main"
        echo ""
        read -p "完成后按回车继续..."

        echo ""
        echo "✅ 代码已推送到 GitHub"
        echo ""
        echo "现在请访问 Railway 完成部署："
        echo "1. 访问 https://railway.app"
        echo "2. 使用 GitHub 登录"
        echo "3. 选择 'Deploy from GitHub repo'"
        echo "4. 选择你的 openclaw-docker 仓库"
        echo "5. 按照 RAILWAY_DEPLOY.md 配置环境变量"
        echo ""
        exit 0
    fi
fi

# 使用 GitHub CLI
echo ""
echo "🔐 登录 GitHub..."

if ! gh auth status &> /dev/null; then
    gh auth login
else
    echo "✅ 已登录 GitHub"
fi

echo ""
echo "📤 创建 GitHub 仓库并推送..."

# 检查仓库是否已存在
if gh repo view openclaw-docker &> /dev/null; then
    echo "⚠️  仓库 openclaw-docker 已存在"
    read -p "是否强制推送? (y/n): " force_push

    if [ "$force_push" = "y" ]; then
        git add .
        git commit -m "Update for Railway deployment" || echo "没有新的更改"
        git push origin main
    fi
else
    # 创建新仓库
    gh repo create openclaw-docker --private --source=. --remote=origin --push
fi

echo ""
echo "✅ 代码已推送到 GitHub!"
echo ""

# 打开 Railway
echo "🌐 准备在浏览器中打开 Railway..."
echo ""
echo "接下来请按照以下步骤操作："
echo ""
echo "1. ✅ 使用 GitHub 账号登录 Railway"
echo "2. ✅ 点击 'New Project'"
echo "3. ✅ 选择 'Deploy from GitHub repo'"
echo "4. ✅ 选择 'openclaw-docker' 仓库"
echo "5. ⚙️  配置环境变量 (复制 .env 文件内容)"
echo "6. 💾 添加 Volume: /home/node/.openclaw"
echo "7. 🌐 生成域名 (Settings → Networking → Generate Domain)"
echo "8. 🔄 重新部署"
echo ""
echo "详细步骤请查看: RAILWAY_DEPLOY.md"
echo ""

read -p "按回车键在浏览器中打开 Railway..."

# 打开 Railway
open "https://railway.app"

echo ""
echo "🎉 准备完成!"
echo ""
echo "📖 详细部署指南: RAILWAY_DEPLOY.md"
echo "⚙️  环境变量模板: .env.railway"
echo ""
echo "需要帮助? 查看文档或问我 😊"
