# 🌤️ 天气应用 - Cloudflare 全栈部署版本

一个基于Vue.js + Cloudflare Workers的现代化天气应用，支持实时天气查询、地理位置搜索和数据可视化。

## ✨ 功能特性

- 🌍 **实时天气查询** - 基于彩云天气API
- 📍 **智能地理位置** - 支持城市名称搜索和GPS定位
- 📊 **数据可视化** - 使用ECharts展示详细天气数据
- 🚀 **全球CDN加速** - 部署在Cloudflare边缘网络
- 📱 **响应式设计** - 完美适配桌面和移动设备
- ⚡ **无服务器架构** - 零运维成本，自动扩缩容

## 🏗️ 技术架构

### 前端技术栈
- **Vue.js 3** - 渐进式JavaScript框架
- **Element Plus** - 企业级UI组件库
- **ECharts** - 专业数据可视化图表库
- **Vue Router** - 官方路由管理器

### 后端技术栈
- **Cloudflare Workers** - 边缘计算平台
- **彩云天气API** - 专业天气数据服务
- **高德地图API** - 地理编码服务

### 部署平台
- **Cloudflare Pages** - 前端静态托管
- **Cloudflare Workers** - 后端API服务
- **全球CDN** - 自动加速和缓存

## 🚀 快速开始

### 1. 环境准备

确保已安装以下工具：
- Node.js 16+ 
- npm 或 yarn
- Git

### 2. 克隆项目

\`\`\`bash
git clone <repository-url>
cd weather
\`\`\`

### 3. 本地开发

#### 启动前端开发服务器
\`\`\`bash
cd fed
npm install
npm run serve
\`\`\`

#### 启动后端开发服务器
\`\`\`bash
cd server
npm install
npm start
\`\`\`

访问 http://localhost:8081 查看应用。

## ☁️ Cloudflare 部署

### 方法一：一键自动部署 (推荐)

1. **配置API密钥**
   \`\`\`bash
   cp .env.example .env
   # 编辑 .env 文件，填入真实的API密钥
   \`\`\`

2. **运行部署脚本**
   \`\`\`bash
   ./deploy-to-cloudflare.sh
   \`\`\`

### 方法二：手动部署

#### 部署后端 (Cloudflare Workers)

1. **安装Wrangler CLI**
   \`\`\`bash
   npm install -g wrangler
   \`\`\`

2. **登录Cloudflare**
   \`\`\`bash
   wrangler login
   \`\`\`

3. **部署Workers**
   \`\`\`bash
   cd workers
   wrangler deploy
   \`\`\`

4. **设置环境变量**
   \`\`\`bash
   wrangler secret put CAIYUN_API_TOKEN
   wrangler secret put AMAP_API_KEY
   \`\`\`

#### 部署前端 (Cloudflare Pages)

1. **构建前端**
   \`\`\`bash
   cd fed
   npm run build
   \`\`\`

2. **部署到Pages**
   \`\`\`bash
   npx wrangler pages publish dist --project-name=weather-app
   \`\`\`

## 🔧 配置说明

### API密钥获取

#### 彩云天气API
1. 访问 [彩云天气开发者平台](https://caiyunapp.com/api/)
2. 注册账户并创建应用
3. 获取API Token

#### 高德地图API
1. 访问 [高德开放平台](https://lbs.amap.com/)
2. 注册开发者账户
3. 创建应用并获取API Key

### 环境变量配置

\`\`\`bash
# .env 文件
CAIYUN_API_TOKEN=your_caiyun_token
AMAP_API_KEY=your_amap_key
WORKER_SUBDOMAIN=weather-api
PAGES_PROJECT_NAME=weather-app
\`\`\`

## 📊 成本分析

### Cloudflare 免费额度
- **Pages**: 无限静态请求，500次构建/月
- **Workers**: 100,000次请求/天
- **总成本**: 完全免费 (在免费额度内)

### 预估使用量
- 页面访问: ~1000次/天
- API调用: ~2000次/天
- 带宽使用: ~1GB/月
- **实际成本**: $0/月

## 🔍 监控和维护

### 查看实时日志
\`\`\`bash
cd workers
wrangler tail
\`\`\`

### 更新部署
\`\`\`bash
# 更新后端
cd workers && wrangler deploy

# 更新前端
cd fed && npm run build && npx wrangler pages publish dist
\`\`\`

## 📱 功能演示

### 主要功能
- ✅ 自动获取当前位置天气
- ✅ 手动搜索城市天气
- ✅ 详细天气数据图表
- ✅ 温度、湿度、风速等指标
- ✅ 空气质量和能见度
- ✅ 响应式移动端适配

### 数据图表
- 🌡️ 温度与体感温度
- 🌧️ 降水量与云量
- 💨 风速与风向
- 🌫️ 能见度与PM2.5
- 📊 气压与湿度
- ☀️ 太阳辐射

## 🛠️ 开发指南

### 项目结构
\`\`\`
weather/
├── fed/                    # 前端Vue.js应用
│   ├── src/
│   │   ├── components/     # Vue组件
│   │   ├── router/         # 路由配置
│   │   └── config.js       # API配置
│   ├── public/             # 静态资源
│   └── dist/               # 构建输出
├── workers/                # Cloudflare Workers后端
│   ├── src/
│   │   └── worker.js       # Workers主文件
│   └── wrangler.toml       # Workers配置
├── server/                 # 本地开发后端
└── .trae/documents/        # 部署文档
\`\`\`

### 本地开发流程
1. 修改代码
2. 本地测试
3. 提交代码
4. 部署到Cloudflare

## 🔒 安全最佳实践

- ✅ API密钥存储在Workers Secrets中
- ✅ 启用CORS安全策略
- ✅ 使用HTTPS加密传输
- ✅ 实施请求频率限制
- ✅ 定期轮换API密钥

## 📞 支持与反馈

如遇问题，请检查：
1. [Cloudflare Workers 文档](https://developers.cloudflare.com/workers/)
2. [Cloudflare Pages 文档](https://developers.cloudflare.com/pages/)
3. [项目Issues](https://github.com/your-repo/issues)

## 📄 许可证

MIT License - 详见 [LICENSE](LICENSE) 文件

---

**🎉 享受你的全球化天气应用！** 

部署完成后，你的应用将运行在全球CDN上，为用户提供快速、可靠的天气查询服务。