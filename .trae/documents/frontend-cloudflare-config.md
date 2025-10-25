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

### 2.1 Vue配置文件调