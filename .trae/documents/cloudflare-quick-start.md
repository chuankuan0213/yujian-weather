# 🚀 天气应用 Cloudflare 快速部署指南

## 📋 部署前准备

### 1. 必要账户
- [Cloudflare 账户](https://dash.cloudflare.com/sign-up) (免费)
- [彩云天气 API](https://caiyunapp.com/api/) 
- [高德地图 API](https://lbs.amap.com/)

### 2. 本地环境
```bash
# 检查 Node.js (需要 16+)
node --version

# 安装 Wrangler CLI
npm install -g wrangler

# 登录 Cloudflare
wrangler login
```

## ⚡ 一键部署

### 方法一：使用自动化脚本 (推荐)

```bash
# 1. 进入项目目录
cd /Users/chuankuan/Desktop/weather

# 2. 创建环境配置
cat > .env << EOF
CAIYUN_API_TOKEN=你的彩云天气API令牌
AMAP_API_KEY=你的高德地图API密钥
WORKER_SUBDOMAIN=weather-api
PAGES_PROJECT_NAME=weather-app
EOF

# 3. 运行部署脚本
chmod +x .trae/documents/deploy-to-cloudflare.sh
./.trae/documents/deploy-to-cloudflare.sh
```

### 方法二：手动部署

#### 步骤1: 部署后端 (Cloudflare Workers)

```bash
# 创建 Workers 项目
mkdir cloudflare-weather && cd cloudflare-weather
mkdir workers && cd workers

# 复制 Worker 代码
cp ../.trae/documents/cloudflare-workers-implementation.js src/worker.js
cp ../.trae/documents/wrangler.toml wrangler.toml

# 设置 API 密钥
wrangler secret put CAIYUN_API_TOKEN
wrangler secret put AMAP_API_KEY

# 部署
wrangler deploy
```

#### 步骤2: 配置前端

```bash
# 进入前端目录
cd ../fed

# 创建生产环境配置
cat > .env.production << EOF
NODE_ENV=production
VUE_APP_API_BASE_URL=https://weather-api.你的用户名.workers.dev
EOF

# 创建配置文件
cat > src/config.js << EOF
const config = {
  API_BASE_URL: process.env.VUE_APP_API_BASE_URL || 'http://localhost:3000'
};
export default config;
EOF
```

#### 步骤3: 更新前端代码

在 `WeatherView.vue` 中添加配置导入：

```javascript
// 在 <script> 部分顶部添加
import config from '../config.js';

// 更新 API 调用地址
// 将所有的 'http://localhost:3000' 替换为 config.API_BASE_URL
```

#### 步骤4: 构建和部署前端

```bash
# 构建前端
npm run build

# 部署到 Cloudflare Pages
npx wrangler pages publish dist --project-name=weather-app
```

## 🔧 配置说明

### API 密钥获取

#### 彩云天气 API
1. 访问 [彩云天气开发者平台](https://caiyunapp.com/api/)
2. 注册账户并创建应用
3. 获取 API Token

#### 高德地图 API
1. 访问 [高德开放平台](https://lbs.amap.com/)
2. 注册开发者账户
3. 创建应用并获取 API Key

### 自定义域名 (可选)

```bash
# 为 Workers 添加自定义域名
wrangler route add "api.yourdomain.com/*" weather-api

# 为 Pages 添加自定义域名
# 在 Cloudflare Dashboard 中配置
```

## 📊 成本分析

### 免费额度
- **Cloudflare Workers**: 100,000 请求/天
- **Cloudflare Pages**: 无限静态托管
- **总成本**: 完全免费 (在免费额度内)

### 付费计划 (如需要)
- **Workers Paid**: $5/月 (1000万请求)
- **Pages Pro**: $20/月 (高级功能)

## 🧪 测试部署

```bash
# 测试 Workers API
curl https://weather-api.你的用户名.workers.dev/health

# 测试地理位置查询
curl "https://weather-api.你的用户名.workers.dev/location?location=北京"

# 测试天气数据
curl "https://weather-api.你的用户名.workers.dev/proxy?myLocation=116.397,39.916"
```

## 🔍 故障排除

### 常见问题

#### 1. API 调用失败
```bash
# 检查 Workers 日志
cd workers
wrangler tail
```

#### 2. CORS 错误
确保 Workers 代码中包含正确的 CORS 头部：
```javascript
headers: {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type',
}
```

#### 3. 前端构建失败
```bash
# 清理并重新安装依赖
cd fed
rm -rf node_modules package-lock.json
npm install
npm run build
```

## 📱 移动端优化

前端已包含响应式设计，自动适配移动设备。

## 🔄 更新部署

### 更新后端
```bash
cd workers
wrangler deploy
```

### 更新前端
```bash
cd fed
npm run build
npx wrangler pages publish dist
```

## 📈 监控和分析

### Cloudflare Analytics
- Workers 请求统计
- Pages 访问统计
- 性能指标监控

### 自定义监控
```javascript
// 在 Workers 中添加日志
console.log('API Request:', request.url);
```

## 🎯 性能优化

### 缓存策略
- 静态资源: 1年缓存
- API 响应: 5分钟缓存
- HTML: 不缓存

### CDN 加速
Cloudflare 全球 CDN 自动加速，无需额外配置。

## 🔐 安全最佳实践

1. **API 密钥安全**
   - 使用 Wrangler Secrets 存储
   - 定期轮换密钥

2. **访问控制**
   - 配置适当的 CORS 策略
   - 考虑添加速率限制

3. **HTTPS**
   - Cloudflare 自动提供 SSL/TLS

## 📞 支持

如遇问题，请检查：
1. [Cloudflare Workers 文档](https://developers.cloudflare.com/workers/)
2. [Cloudflare Pages 文档](https://developers.cloudflare.com/pages/)
3. [Wrangler CLI 文档](https://developers.cloudflare.com/workers/wrangler/)

---

**🎉 恭喜！你的天气应用现在运行在全球 CDN 上！** 

访问你的应用：`https://weather-app.pages.dev`