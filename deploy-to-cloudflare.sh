#!/bin/bash

# 天气应用 Cloudflare 完整部署脚本
# 使用方法: ./deploy-to-cloudflare.sh

set -e  # 遇到错误时退出

echo "🚀 开始部署天气应用到 Cloudflare..."

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检查必要工具
check_requirements() {
    echo -e "${BLUE}📋 检查部署要求...${NC}"
    
    # 检查Node.js
    if ! command -v node &> /dev/null; then
        echo -e "${RED}❌ Node.js 未安装，请先安装 Node.js${NC}"
        exit 1
    fi
    
    # 检查npm
    if ! command -v npm &> /dev/null; then
        echo -e "${RED}❌ npm 未安装${NC}"
        exit 1
    fi
    
    # 检查wrangler
    if ! command -v wrangler &> /dev/null; then
        echo -e "${YELLOW}⚠️  Wrangler CLI 未安装，正在安装...${NC}"
        npm install -g wrangler
    fi
    
    echo -e "${GREEN}✅ 所有要求已满足${NC}"
}

# 设置环境变量
setup_environment() {
    echo -e "${BLUE}🔧 设置环境变量...${NC}"
    
    # 检查是否存在.env文件
    if [ ! -f ".env" ]; then
        echo -e "${YELLOW}⚠️  .env 文件不存在，创建示例文件...${NC}"
        cat > .env << EOF
# Cloudflare Workers 环境变量
CAIYUN_API_TOKEN=your_caiyun_api_token_here
AMAP_API_KEY=your_amap_api_key_here
WORKER_SUBDOMAIN=weather-api
PAGES_PROJECT_NAME=weather-app
EOF
        echo -e "${RED}❌ 请编辑 .env 文件并填入正确的API密钥，然后重新运行脚本${NC}"
        exit 1
    fi
    
    # 加载环境变量
    source .env
    
    # 验证必要的环境变量
    if [ -z "$CAIYUN_API_TOKEN" ] || [ "$CAIYUN_API_TOKEN" = "your_caiyun_api_token_here" ]; then
        echo -e "${RED}❌ 请在 .env 文件中设置正确的 CAIYUN_API_TOKEN${NC}"
        exit 1
    fi
    
    if [ -z "$AMAP_API_KEY" ] || [ "$AMAP_API_KEY" = "your_amap_api_key_here" ]; then
        echo -e "${RED}❌ 请在 .env 文件中设置正确的 AMAP_API_KEY${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ 环境变量设置完成${NC}"
}

# 创建Workers项目结构
setup_workers_project() {
    echo -e "${BLUE}📁 创建 Workers 项目结构...${NC}"
    
    # 创建workers目录
    mkdir -p workers/src
    
    # 复制worker代码
    if [ -f ".trae/documents/cloudflare-workers-implementation.js" ]; then
        cp .trae/documents/cloudflare-workers-implementation.js workers/src/worker.js
        echo -e "${GREEN}✅ Worker 代码已复制${NC}"
    else
        echo -e "${RED}❌ Worker 实现文件不存在${NC}"
        exit 1
    fi
    
    # 复制wrangler配置
    if [ -f ".trae/documents/wrangler.toml" ]; then
        cp .trae/documents/wrangler.toml workers/wrangler.toml
        echo -e "${GREEN}✅ Wrangler 配置已复制${NC}"
    else
        echo -e "${RED}❌ Wrangler 配置文件不存在${NC}"
        exit 1
    fi
    
    # 创建package.json
    cat > workers/package.json << EOF
{
  "name": "weather-api-workers",
  "version": "1.0.0",
  "description": "Weather API on Cloudflare Workers",
  "main": "src/worker.js",
  "scripts": {
    "dev": "wrangler dev",
    "deploy": "wrangler deploy",
    "tail": "wrangler tail"
  },
  "keywords": ["weather", "api", "cloudflare", "workers"],
  "author": "",
  "license": "MIT"
}
EOF
    
    echo -e "${GREEN}✅ Workers 项目结构创建完成${NC}"
}

# 部署后端到Cloudflare Workers
deploy_backend() {
    echo -e "${BLUE}🔧 部署后端到 Cloudflare Workers...${NC}"
    
    cd workers
    
    # 登录Cloudflare (如果需要)
    echo -e "${YELLOW}🔐 检查 Cloudflare 登录状态...${NC}"
    
    # 使用gtimeout命令避免卡住，设置10秒超时 (macOS兼容)
    if command -v gtimeout &> /dev/null; then
        TIMEOUT_CMD="gtimeout"
    elif command -v timeout &> /dev/null; then
        TIMEOUT_CMD="timeout"
    else
        # 如果没有timeout命令，安装coreutils
        echo -e "${YELLOW}安装 coreutils (包含 gtimeout)...${NC}"
        if command -v brew &> /dev/null; then
            brew install coreutils
            TIMEOUT_CMD="gtimeout"
        else
            echo -e "${YELLOW}⚠️  无法安装 timeout 工具，将直接执行命令${NC}"
            TIMEOUT_CMD=""
        fi
    fi
    
    if [ -n "$TIMEOUT_CMD" ] && $TIMEOUT_CMD 10 wrangler whoami &> /dev/null; then
        echo -e "${GREEN}✅ 已登录 Cloudflare${NC}"
    else
        echo -e "${YELLOW}⚠️  未登录或登录检查超时，开始登录流程...${NC}"
        echo -e "${YELLOW}请在浏览器中完成 Cloudflare 登录:${NC}"
        
        # 尝试登录，如果失败则提供手动指导
        if [ -n "$TIMEOUT_CMD" ] && ! $TIMEOUT_CMD 60 wrangler login; then
            echo -e "${RED}❌ 自动登录失败或超时${NC}"
            echo -e "${YELLOW}请手动执行以下步骤:${NC}"
            echo -e "${YELLOW}1. 在新终端中运行: cd workers && wrangler login${NC}"
            echo -e "${YELLOW}2. 完成登录后，重新运行此脚本${NC}"
            exit 1
        fi
        
        # 再次验证登录状态
        if [ -n "$TIMEOUT_CMD" ] && ! $TIMEOUT_CMD 5 wrangler whoami &> /dev/null; then
            echo -e "${RED}❌ 登录验证失败${NC}"
            echo -e "${YELLOW}请确保已成功登录 Cloudflare 账户${NC}"
            exit 1
        fi
        
        echo -e "${GREEN}✅ 登录成功${NC}"
    fi
    
    # 设置secrets
    echo -e "${BLUE}🔑 设置 API 密钥...${NC}"
    
    echo -e "${YELLOW}设置彩云天气 API Token...${NC}"
    if [ -n "$TIMEOUT_CMD" ]; then
        if ! $TIMEOUT_CMD 30 bash -c "echo '$CAIYUN_API_TOKEN' | wrangler secret put CAIYUN_API_TOKEN"; then
            echo -e "${RED}❌ 设置彩云天气 API Token 失败或超时${NC}"
            exit 1
        fi
    else
        echo "$CAIYUN_API_TOKEN" | wrangler secret put CAIYUN_API_TOKEN
    fi
    
    echo -e "${YELLOW}设置高德地图 API Key...${NC}"
    if [ -n "$TIMEOUT_CMD" ]; then
        if ! $TIMEOUT_CMD 30 bash -c "echo '$AMAP_API_KEY' | wrangler secret put AMAP_API_KEY"; then
            echo -e "${RED}❌ 设置高德地图 API Key 失败或超时${NC}"
            exit 1
        fi
    else
        echo "$AMAP_API_KEY" | wrangler secret put AMAP_API_KEY
    fi
    
    echo -e "${GREEN}✅ API 密钥设置完成${NC}"
    
    # 部署Workers
    echo -e "${BLUE}🚀 部署 Workers...${NC}"
    if [ -n "$TIMEOUT_CMD" ]; then
        if ! $TIMEOUT_CMD 120 wrangler deploy; then
            echo -e "${RED}❌ Workers 部署失败或超时${NC}"
            echo -e "${YELLOW}请检查网络连接和 Cloudflare 账户状态${NC}"
            exit 1
        fi
    else
        wrangler deploy
    fi
    
    # 获取Workers URL
    echo -e "${BLUE}🔍 获取 Workers URL...${NC}"
    if [ -n "$TIMEOUT_CMD" ]; then
        WORKER_URL=$($TIMEOUT_CMD 10 wrangler subdomain get 2>/dev/null | grep -o 'https://[^[:space:]]*' || echo "https://${WORKER_SUBDOMAIN}.workers.dev")
    else
        WORKER_URL=$(wrangler subdomain get 2>/dev/null | grep -o 'https://[^[:space:]]*' || echo "https://${WORKER_SUBDOMAIN}.workers.dev")
    fi
    echo -e "${GREEN}✅ 后端部署完成！${NC}"
    echo -e "${GREEN}🌐 Workers URL: ${WORKER_URL}${NC}"
    
    cd ..
    
    # 保存Worker URL到环境变量
    echo "WORKER_URL=${WORKER_URL}" >> .env
}

# 配置前端
setup_frontend() {
    echo -e "${BLUE}🎨 配置前端...${NC}"
    
    cd fed
    
    # 安装依赖
    echo -e "${BLUE}📦 安装前端依赖...${NC}"
    npm install
    
    # 创建生产环境配置
    cat > .env.production << EOF
NODE_ENV=production
VUE_APP_API_BASE_URL=${WORKER_URL}
EOF
    
    # 更新配置文件
    if [ ! -f "src/config.js" ]; then
        cat > src/config.js << EOF
const config = {
  API_BASE_URL: process.env.VUE_APP_API_BASE_URL || 'http://localhost:3000'
};

export default config;
EOF
    fi
    
    echo -e "${GREEN}✅ 前端配置完成${NC}"
    cd ..
}

# 构建前端
build_frontend() {
    echo -e "${BLUE}🔨 构建前端...${NC}"
    
    cd fed
    npm run build
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ 前端构建成功${NC}"
    else
        echo -e "${RED}❌ 前端构建失败${NC}"
        exit 1
    fi
    
    cd ..
}

# 部署前端到Cloudflare Pages
deploy_frontend() {
    echo -e "${BLUE}🌐 部署前端到 Cloudflare Pages...${NC}"
    
    cd fed
    
    # 使用wrangler部署到Pages
    if [ -n "$PAGES_PROJECT_NAME" ]; then
        echo -e "${BLUE}🚀 部署到 Pages 项目: ${PAGES_PROJECT_NAME}${NC}"
        npx wrangler pages publish dist --project-name="$PAGES_PROJECT_NAME"
        
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✅ 前端部署成功${NC}"
            PAGES_URL="https://${PAGES_PROJECT_NAME}.pages.dev"
            echo -e "${GREEN}🌐 前端 URL: ${PAGES_URL}${NC}"
        else
            echo -e "${YELLOW}⚠️  自动部署失败，请手动部署到 Cloudflare Pages${NC}"
            echo -e "${YELLOW}📁 构建文件位置: fed/dist/${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  PAGES_PROJECT_NAME 未设置，跳过自动部署${NC}"
        echo -e "${YELLOW}📁 请手动将 fed/dist/ 目录上传到 Cloudflare Pages${NC}"
    fi
    
    cd ..
}

# 测试部署
test_deployment() {
    echo -e "${BLUE}🧪 测试部署...${NC}"
    
    # 测试Workers健康检查
    if [ -n "$WORKER_URL" ]; then
        echo -e "${BLUE}🔍 测试 Workers API...${NC}"
        HEALTH_CHECK=$(curl -s "${WORKER_URL}/health" || echo "failed")
        
        if [[ "$HEALTH_CHECK" == *"OK"* ]]; then
            echo -e "${GREEN}✅ Workers API 运行正常${NC}"
        else
            echo -e "${RED}❌ Workers API 测试失败${NC}"
        fi
    fi
    
    # 测试前端
    if [ -n "$PAGES_URL" ]; then
        echo -e "${BLUE}🔍 测试前端页面...${NC}"
        FRONTEND_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "$PAGES_URL" || echo "000")
        
        if [ "$FRONTEND_STATUS" = "200" ]; then
            echo -e "${GREEN}✅ 前端页面访问正常${NC}"
        else
            echo -e "${RED}❌ 前端页面访问失败 (状态码: $FRONTEND_STATUS)${NC}"
        fi
    fi
}

# 显示部署总结
show_summary() {
    echo -e "\n${GREEN}🎉 部署完成！${NC}"
    echo -e "${BLUE}📋 部署总结:${NC}"
    echo -e "   ${GREEN}🔧 后端 (Cloudflare Workers):${NC} ${WORKER_URL:-'请手动部署'}"
    echo -e "   ${GREEN}🌐 前端 (Cloudflare Pages):${NC} ${PAGES_URL:-'请手动部署'}"
    echo -e "\n${BLUE}🔧 管理命令:${NC}"
    echo -e "   ${YELLOW}查看 Workers 日志:${NC} cd workers && wrangler tail"
    echo -e "   ${YELLOW}更新 Workers:${NC} cd workers && wrangler deploy"
    echo -e "   ${YELLOW}更新前端:${NC} cd fed && npm run build && npx wrangler pages publish dist"
    echo -e "\n${GREEN}✨ 享受你的天气应用吧！${NC}"
}

# 主函数
main() {
    echo -e "${GREEN}🌤️  天气应用 Cloudflare 部署脚本${NC}"
    echo -e "${BLUE}================================================${NC}"
    
    check_requirements
    setup_environment
    setup_workers_project
    deploy_backend
    setup_frontend
    build_frontend
    deploy_frontend
    test_deployment
    show_summary
}

# 错误处理
trap 'echo -e "${RED}❌ 部署过程中发生错误${NC}"; exit 1' ERR

# 运行主函数
main "$@"