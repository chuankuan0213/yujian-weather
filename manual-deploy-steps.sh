#!/bin/bash

# 手动部署步骤脚本
# 如果自动部署脚本卡住，可以使用这个脚本手动执行各个步骤

echo "🔧 手动部署天气应用到 Cloudflare"
echo "=================================="

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}步骤 1: 检查 Wrangler 安装${NC}"
if ! command -v wrangler &> /dev/null; then
    echo -e "${YELLOW}安装 Wrangler...${NC}"
    npm install -g wrangler
fi

echo -e "${BLUE}步骤 2: 手动登录 Cloudflare${NC}"
echo -e "${YELLOW}请在新终端中执行以下命令:${NC}"
echo "cd workers"
echo "wrangler login"
echo ""
echo -e "${YELLOW}完成登录后按 Enter 继续...${NC}"
read -p ""

echo -e "${BLUE}步骤 3: 验证登录状态${NC}"
cd workers
if wrangler whoami; then
    echo -e "${GREEN}✅ 登录成功${NC}"
else
    echo -e "${RED}❌ 登录失败，请重新登录${NC}"
    exit 1
fi

echo -e "${BLUE}步骤 4: 设置环境变量${NC}"
echo -e "${YELLOW}请确保 .env 文件包含以下变量:${NC}"
echo "CAIYUN_API_TOKEN=your_token"
echo "AMAP_API_KEY=your_key"
echo ""

# 读取环境变量
if [ -f "../.env" ]; then
    source ../.env
    echo -e "${GREEN}✅ 环境变量已加载${NC}"
else
    echo -e "${RED}❌ .env 文件不存在${NC}"
    exit 1
fi

echo -e "${BLUE}步骤 5: 设置 Secrets${NC}"
echo -e "${YELLOW}设置彩云天气 API Token...${NC}"
echo "$CAIYUN_API_TOKEN" | wrangler secret put CAIYUN_API_TOKEN

echo -e "${YELLOW}设置高德地图 API Key...${NC}"
echo "$AMAP_API_KEY" | wrangler secret put AMAP_API_KEY

echo -e "${BLUE}步骤 6: 部署 Workers${NC}"
wrangler deploy

echo -e "${BLUE}步骤 7: 获取 Workers URL${NC}"
WORKER_URL=$(wrangler subdomain get 2>/dev/null | grep -o 'https://[^[:space:]]*' || echo "请手动获取 Workers URL")
echo -e "${GREEN}Workers URL: ${WORKER_URL}${NC}"

echo -e "${BLUE}步骤 8: 配置前端${NC}"
cd ../fed
echo -e "${YELLOW}更新前端配置...${NC}"

# 更新前端配置
cat > .env.production << EOF
VUE_APP_API_BASE_URL=${WORKER_URL}
EOF

echo -e "${BLUE}步骤 9: 构建前端${NC}"
npm run build

echo -e "${GREEN}🎉 手动部署完成！${NC}"
echo -e "${GREEN}Workers URL: ${WORKER_URL}${NC}"
echo -e "${YELLOW}前端文件已构建到 dist/ 目录${NC}"
echo -e "${YELLOW}请将 dist/ 目录内容上传到 Cloudflare Pages${NC}"