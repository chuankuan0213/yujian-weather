# 天气应用 Cloudflare Workers 后端

这是天气应用的Cloudflare Workers后端实现，提供天气数据查询和地理位置查询API。

## 功能特性

- 🌤️ 天气数据查询 (彩云天气API)
- 📍 地理位置查询 (高德地图API)
- 🔒 CORS支持
- 🚀 全球CDN加速
- 📊 健康检查端点

## API端点

### 1. 天气数据查询
```
GET /proxy?myLocation={经纬度}
```

### 2. 地理位置查询
```
GET /location?location={城市名称}
```

### 3. 健康检查
```
GET /health
```

## 部署步骤

### 1. 安装依赖
```bash
npm install
```

### 2. 登录Cloudflare
```bash
npm run login
```

### 3. 设置环境变量
```bash
wrangler secret put CAIYUN_API_TOKEN
wrangler secret put AMAP_API_KEY
```

### 4. 本地开发
```bash
npm run dev
```

### 5. 部署到生产环境
```bash
npm run deploy
```

## 环境变量

需要设置以下环境变量：

- `CAIYUN_API_TOKEN`: 彩云天气API令牌
- `AMAP_API_KEY`: 高德地图API密钥

## 监控

查看实时日志：
```bash
npm run tail
```

## 配置

编辑 `wrangler.toml` 文件来修改Workers配置。