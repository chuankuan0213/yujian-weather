# 前端 Cloudflare Pages 配置指南

## 1. 前端代码调整

### 1.1 API基础URL配置

需要修改前端代码中的API调用地址，从本地开发环境切换到Cloudflare Workers。

#### 创建环境配置文件

在 `fed/src/` 目录下创建 `config.js`:

```javascript
// fed/src/config.js
const config = {
  // 开发环境
  development: {
    API_BASE_URL: 'http://localhost:3000'
  },
  // 生产环境 - Cloudflare Workers
  production: {
    API_BASE_URL: 'https://weather-api.your-subdomain.workers.dev'
  }
};

// 根据环境变量选择配置
const currentConfig = config[process.env.NODE_ENV] || config.development;

export default currentConfig;
```

### 1.2 修改WeatherView.vue中的API调用

需要更新 `WeatherView.vue` 中的API调用地址：

```javascript
// 在WeatherView.vue的<script>部分添加
import config from '../config.js';

// 修改fetchWeatherData方法
fetchWeatherData() {
  fetch(`${config.API_BASE_URL}/proxy?myLocation=` + this.myLocation)
    .then(response => {
      if (response.status === 429) {
        this.error = '请求过多，请稍后再试。';
        return;
      }
      if (!response.ok) {
        throw new Error(`HTTP错误！状态：${response.status}`);
      }
      return response.json();
    })
    .then(data => {
      this.weatherData = data;
      this.initCharts();
    })
    .catch(error => {
      this.error = '获取数据错误：' + error.message;
    });
},

// 修改fetchLocationData方法
fetchLocationData() {
  // 输入验证
  if (!this.form.name || this.form.name.trim() === '') {
    this.locationError = '请输入地点名称';
    return;
  }

  this.error = null;
  this.locationError = '';
  this.isLoadingLocation = true;
  
  // 传入地点名称，使用encodeURIComponent编码中文
  const encodedLocation = encodeURIComponent(this.form.name.trim());
  
  fetch(`${config.API_BASE_URL}/location?location=${encodedLocation}`)
    .then(response => {
      if (response.status === 429) {
        throw new Error('请求过多，请稍后再试');
      }
      if (response.status === 404) {
        throw new Error('未找到该地点，请检查地点名称是否正确');
      }
      if (!response.ok) {
        throw new Error(`服务器错误：${response.status}`);
      }
      return response.json();
    })
    .then(data => {
      console.log('Location data:', data);
      
      // 检查返回的数据格式
      if (!data || !data.location) {
        throw new Error('获取地点信息失败，请尝试输入更具体的地点名称');
      }
      
      this.myLocation = data.location;
      this.formatted_address = data.formatted_address || this.form.name;
      this.dialogFormVisible = false;
      this.isLoadingLocation = false;
      
      // 获取天气数据
      this.fetchWeatherData();
    })
    .catch(error => {
      console.error('Location fetch error:', error);
      this.isLoadingLocation = false;
      this.locationError = error.message || '获取地点信息失败，请重试';
    });
}
```

## 2. 构建配置优化

### 2.1 Vue配置文件调整

修改 `fed/vue.config.js` (如果不存在则创建):

```javascript
// fed/vue.config.js
const { defineConfig } = require('@vue/cli-service');

module.exports = defineConfig({
  transpileDependencies: true,
  
  // 生产环境配置
  productionSourceMap: false,
  
  // 公共路径配置
  publicPath: process.env.NODE_ENV === 'production' ? '/' : '/',
  
  // 输出目录
  outputDir: 'dist',
  
  // 静态资源目录
  assetsDir: 'static',
  
  // Webpack配置优化
  configureWebpack: {
    optimization: {
      splitChunks: {
        chunks: 'all',
        cacheGroups: {
          vendor: {
            name: 'chunk-vendors',
            test: /[\\/]node_modules[\\/]/,
            priority: 10,
            chunks: 'initial'
          },
          elementPlus: {
            name: 'chunk-element-plus',
            test: /[\\/]node_modules[\\/]element-plus[\\/]/,
            priority: 20
          },
          echarts: {
            name: 'chunk-echarts',
            test: /[\\/]node_modules[\\/]echarts[\\/]/,
            priority: 20
          }
        }
      }
    }
  },
  
  // 开发服务器配置
  devServer: {
    port: 8081,
    open: true,
    proxy: {
      '/api': {
        target: 'http://localhost:3000',
        changeOrigin: true,
        pathRewrite: {
          '^/api': ''
        }
      }
    }
  }
});
```

### 2.2 环境变量配置

创建环境变量文件：

#### `.env.development` (开发环境)
```bash
NODE_ENV=development
VUE_APP_API_BASE_URL=http://localhost:3000
```

#### `.env.production` (生产环境)
```bash
NODE_ENV=production
VUE_APP_API_BASE_URL=https://weather-api.your-subdomain.workers.dev
```

### 2.3 更新配置文件使用环境变量

修改 `fed/src/config.js`:

```javascript
// fed/src/config.js
const config = {
  API_BASE_URL: process.env.VUE_APP_API_BASE_URL || 'http://localhost:3000'
};

export default config;
```

## 3. Cloudflare Pages 部署配置

### 3.1 构建设置

在Cloudflare Pages中配置以下构建设置：

```yaml
Framework preset: Vue
Build command: npm run build
Build output directory: dist
Root directory: fed
Node.js version: 18
```

### 3.2 环境变量设置

在Cloudflare Pages的环境变量中设置：

```bash
NODE_ENV=production
VUE_APP_API_BASE_URL=https://weather-api.your-subdomain.workers.dev
```

### 3.3 自动部署配置

如果使用Git集成：

```yaml
# 生产分支
Production branch: main
Build command: npm run build
Build output directory: dist
Root directory: fed

# 预览分支
Preview branches: All branches except production branch
```

## 4. 性能优化配置

### 4.1 资源压缩

在 `fed/public/` 目录下创建 `_headers` 文件：

```
/*
  Cache-Control: public, max-age=31536000
  
/*.html
  Cache-Control: public, max-age=0, must-revalidate

/*.js
  Cache-Control: public, max-age=31536000, immutable

/*.css
  Cache-Control: public, max-age=31536000, immutable

/*.png
  Cache-Control: public, max-age=31536000, immutable

/*.jpg
  Cache-Control: public, max-age=31536000, immutable

/*.svg
  Cache-Control: public, max-age=31536000, immutable
```

### 4.2 重定向配置

在 `fed/public/` 目录下创建 `_redirects` 文件：

```
# SPA重定向规则
/*    /index.html   200

# API代理 (可选，如果需要)
/api/*  https://weather-api.your-subdomain.workers.dev/:splat  200
```

## 5. 部署脚本

### 5.1 创建部署脚本

创建 `fed/scripts/deploy.sh`:

```bash
#!/bin/bash

# 前端部署脚本
echo "开始构建前端..."

# 安装依赖
npm install

# 构建生产版本
npm run build

echo "构建完成！"
echo "请将 dist/ 目录上传到 Cloudflare Pages"
echo "或者使用 Wrangler CLI 进行部署"

# 可选：使用Wrangler部署到Pages
# npx wrangler pages publish dist --project-name=weather-app
```

### 5.2 Package.json脚本

在 `fed/package.json` 中添加部署脚本：

```json
{
  "scripts": {
    "serve": "vue-cli-service serve",
    "build": "vue-cli-service build",
    "build:prod": "NODE_ENV=production vue-cli-service build",
    "lint": "vue-cli-service lint",
    "deploy": "npm run build:prod && echo 'Build completed! Ready for Cloudflare Pages deployment.'"
  }
}
```

## 6. 测试配置

### 6.1 本地测试

```bash
# 测试开发环境
cd fed
npm run serve

# 测试生产构建
npm run build
npx serve -s dist -l 3000
```

### 6.2 部署后测试

部署到Cloudflare Pages后，测试以下功能：

1. **页面加载测试**
   - 访问主页是否正常加载
   - 检查控制台是否有错误

2. **API连接测试**
   - 测试地理位置查询功能
   - 测试天气数据获取功能

3. **响应式测试**
   - 测试桌面端显示
   - 测试移动端显示

## 7. 故障排除

### 7.1 常见问题

#### 问题1: API调用失败
```
错误: Failed to fetch
解决: 检查API_BASE_URL是否正确配置
```

#### 问题2: CORS错误
```
错误: Access to fetch blocked by CORS policy
解决: 确保Workers中正确配置了CORS头部
```

#### 问题3: 构建失败
```
错误: Module not found
解决: 检查依赖是否正确安装，Node.js版本是否匹配
```

### 7.2 调试方法

```javascript
// 在WeatherView.vue中添加调试信息
mounted() {
  console.log('API Base URL:', config.API_BASE_URL);
  console.log('Environment:', process.env.NODE_ENV);
  // ... 其他初始化代码
}
```

## 8. 部署检查清单

### 8.1 部署前检查
- [ ] 环境变量已正确配置
- [ ] API调用地址已更新
- [ ] 构建配置已优化
- [ ] 本地测试通过

### 8.2 部署后验证
- [ ] 页面正常加载
- [ ] API调用正常
- [ ] 移动端适配正常
- [ ] 性能表现良好

---

**配置完成后，你的前端将完美运行在Cloudflare Pages上！** 🚀