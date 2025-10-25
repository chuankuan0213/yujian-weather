<template>
  <div class="weather-app">
    <div class="weather-container">
      <div v-if="error" class="error">{{ error }}</div>
      <div v-if="!error && weatherData" class="weather-content">
        <div class="location">
          <h2>{{ formatted_address }}天气预报 <el-button @click="handleSearch" type="primary" :icon="Location" circle /></h2>
          <p>{{ weatherData.result.hourly.description }}</p>
        </div>
        
        <el-card class="weather-summary" shadow="hover">
          <div class="summary">
            <h3>温馨提示</h3>
            <el-icon>
              <Sunny />
            </el-icon>
            <span>
              {{
                weatherData.result.hourly.cloudrate[0].value < 0.2 ? '晴朗' : weatherData.result.hourly.cloudrate[0].value <
                  0.5 ? '少云' : weatherData.result.hourly.cloudrate[0].value < 0.8 ? '多云' : '阴天' }}, 降水概率 {{
                  weatherData.result.hourly.precipitation[0].probability }}%， 体感温度 {{
                  weatherData.result.hourly.apparent_temperature[0].value }}°C， 风速 {{
                  weatherData.result.hourly.wind[0].speed }} m/s </span>
          </div>
        </el-card>
        
        <div class="summaries" v-if="summaries.length">
          <h3>温馨提示</h3>
          <div v-for="(summary, index) in summaries" :key="index" class="summary">{{ summary || '-' }}</div>
        </div>
        
        <div class="charts-grid">
          <div v-for="(option, index) in chartOptions" :key="index" ref="charts" class="chart"></div>
        </div>
      </div>
    </div>
  </div>

  <el-dialog v-model="dialogFormVisible" title="选择地点" :width="dialogWidth">
    <el-form :model="form" @submit.prevent="fetchLocationData">
      <el-form-item label="地点名称" :error="locationError">
        <el-input 
          v-model="form.name" 
          autocomplete="off" 
          placeholder="请输入城市名称，如：北京、上海、广州"
          :disabled="isLoadingLocation"
          @keyup.enter="handleEnterKey"
          @keydown.enter.prevent="handleEnterKey"
          ref="locationInput"
        />
      </el-form-item>
      <div v-if="locationError" class="location-error">
        <el-icon><Warning /></el-icon>
        {{ locationError }}
      </div>
    </el-form>
    <template #footer>
      <div class="dialog-footer">
        <el-button @click="dialogFormVisible = false" :disabled="isLoadingLocation">取消</el-button>
        <el-button 
          type="primary" 
          @click="fetchLocationData"
          :loading="isLoadingLocation"
          :disabled="!form.name || form.name.trim() === ''"
        >
          {{ isLoadingLocation ? '查询中...' : '确认' }}
        </el-button>
      </div>
    </template>
  </el-dialog>

</template>

<script setup>
import { Location, Sunny, Warning } from '@element-plus/icons-vue';
</script>

<script>
import * as echarts from 'echarts';
import dayjs from 'dayjs';

export default {
  data() {
    return {
      myLocation: '',
      formatted_address: this.myLocation || '佛山南海',
      weatherData: null,
      error: null,
      chartOptions: [],
      summaries: [],
      form: {
        name: '',
      },
      dialogFormVisible: false,
      dialogWidth: window.innerWidth < 768 ? '90vw' : '500px', // 小屏使用90%视窗宽度，大屏固定500px
      isLoadingLocation: false, // 添加加载状态
      locationError: '' // 添加地点查询专用错误信息
    };
  },
  mounted() {
    window.addEventListener('resize', this.resizeCharts);
    this.getLocation();
    setTimeout(() => {
      this.fetchWeatherData();
    }, 100);
  },
  beforeUnmount() {
    window.removeEventListener('resize', this.resizeCharts);
  },
  methods: {
    fetchWeatherData() {
      fetch('http://localhost:3000/proxy?myLocation=' + this.myLocation)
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
    initCharts() {
      const timeData = this.weatherData.result.hourly.temperature.map(item => dayjs(item.datetime).format('HH') + '时');

      this.chartOptions = [
        {
          title: { 
            text: '降水与云量',
            left: 20,
            top: 15,
            textStyle: {
              fontSize: 16,
              fontWeight: 'bold',
              color: '#2c3e50'
            }
          },
          tooltip: { trigger: 'axis' },
          xAxis: { type: 'category', data: timeData },
          yAxis: { type: 'value' },
          series: [
            {
              name: '降水量 (mm)',
              type: 'line',
              data: this.weatherData.result.hourly.precipitation.map(item => item.value),
            },
            {
              name: '降水概率 (%)',
              type: 'line',
              data: this.weatherData.result.hourly.precipitation.map(item => item.probability),
              smooth: true,
            },
            {
              name: '云量 (0.0-1.0)',
              type: 'line',
              data: this.weatherData.result.hourly.cloudrate.map(item => item.value),
              smooth: true,
            },
          ],
        },
        {
          title: { 
            text: '气温与体感温度 (°C)',
            left: 20,
            top: 15,
            textStyle: {
              fontSize: 16,
              fontWeight: 'bold',
              color: '#2c3e50'
            }
          },
          tooltip: { trigger: 'axis' },
          xAxis: { type: 'category', data: timeData },
          yAxis: { type: 'value' },
          series: [
            {
              name: '地表 2 米气温',
              type: 'line',
              data: this.weatherData.result.hourly.temperature.map(item => item.value),
              smooth: true,
            },
            {
              name: '体感温度',
              type: 'line',
              data: this.weatherData.result.hourly.apparent_temperature.map(item => item.value),
              smooth: true,
            },
          ],
        },
        {
          title: { 
            text: '气压与湿度',
            left: 20,
            top: 15,
            textStyle: {
              fontSize: 16,
              fontWeight: 'bold',
              color: '#2c3e50'
            }
          },
          tooltip: { trigger: 'axis' },
          xAxis: { type: 'category', data: timeData },
          yAxis: { type: 'value' },
          series: [
            {
              name: '地面气压 (hPa)',
              type: 'line',
              data: this.weatherData.result.hourly.pressure.map(item => item.value / 100),
              smooth: true,
            },
            {
              name: '相对湿度 (%)',
              type: 'line',
              data: this.weatherData.result.hourly.humidity.map(item => item.value * 100),
              smooth: true,
            },
          ],
        },
        {
          title: { 
            text: '风速与风向',
            left: 20,
            top: 15,
            textStyle: {
              fontSize: 16,
              fontWeight: 'bold',
              color: '#2c3e50'
            }
          },
          tooltip: { trigger: 'axis' },
          xAxis: { type: 'category', data: timeData },
          yAxis: { type: 'value' },
          series: [
            {
              name: '风速 (m/s)',
              type: 'line',
              data: this.weatherData.result.hourly.wind.map(item => item.speed),
              smooth: true,
            },
            {
              name: '风向 (°)',
              type: 'line',
              data: this.weatherData.result.hourly.wind.map(item => item.direction),
              smooth: true,
            },
          ],
        },
        {
          title: { 
            text: '能见度与PM2.5',
            left: 20,
            top: 15,
            textStyle: {
              fontSize: 16,
              fontWeight: 'bold',
              color: '#2c3e50'
            }
          },
          tooltip: { trigger: 'axis' },
          xAxis: { type: 'category', data: timeData },
          yAxis: { type: 'value' },
          series: [
            {
              name: '能见度 (km)',
              type: 'line',
              data: this.weatherData.result.hourly.visibility.map(item => item.value),
              smooth: true,
            },
            {
              name: 'PM2.5 (μg/m³)',
              type: 'line',
              data: this.weatherData.result.hourly.air_quality.pm25.map(item => item.value),
              smooth: true,
            },
            {
              name: 'AQI (国标)',
              type: 'line',
              data: this.weatherData.result.hourly.air_quality.aqi.map(item => item.value.chn),
              smooth: true,
            },
          ],
        },
        {
          title: { 
            text: '向下短波辐射通量',
            left: 20,
            top: 15,
            textStyle: {
              fontSize: 16,
              fontWeight: 'bold',
              color: '#2c3e50'
            }
          },
          tooltip: { trigger: 'axis' },
          xAxis: { type: 'category', data: timeData },
          yAxis: { type: 'value' },
          series: [
            {
              name: '向下短波辐射通量 (W/m²)',
              type: 'line',
              data: this.weatherData.result.hourly.dswrf.map(item => item.value),
              smooth: true,
            },
          ],
        },
      ];

      // 生成概括信息
      this.summaries = [];

      // 降水概率概括
      const precipitationProbabilities = this.weatherData.result.hourly.precipitation.map(item => item.probability);
      const timePeriodsWithHighPrecipitation = timeData.filter((_, index) => precipitationProbabilities[index] > 0.5);
      if (timePeriodsWithHighPrecipitation.length > 0) {
        this.summaries.push(`${timePeriodsWithHighPrecipitation.join(', ')}点降水概率超过50%。`);
      }

      // 气温概括
      const temperatures = this.weatherData.result.hourly.temperature.map(item => item.value);
      const highTemp = Math.max(...temperatures);
      const lowTemp = Math.min(...temperatures);
      const highTempTime = timeData[temperatures.indexOf(highTemp)];
      const lowTempTime = timeData[temperatures.indexOf(lowTemp)];

      if (highTemp > 30) {
        this.summaries.push(`高温预警：气温最高达到 ${highTemp}°C，出现在 ${highTempTime}点。`);
      }
      if (lowTemp < 0) {
        this.summaries.push(`低温预警：气温最低降至 ${lowTemp}°C，出现在 ${lowTempTime}点。`);
      }

      // 风速概括
      const windSpeeds = this.weatherData.result.hourly.wind.map(item => item.speed);
      const maxWindSpeed = Math.max(...windSpeeds);
      const maxWindSpeedTime = timeData[windSpeeds.indexOf(maxWindSpeed)];
      if (maxWindSpeed > 30) {
        this.summaries.push(`${maxWindSpeedTime}点风速较大，最高风速超过 30 m/s。`);
      }

      this.$nextTick(() => {
        this.chartOptions.forEach((option, index) => {
          // 检查并销毁已有图表实例
          const chartDom = this.$refs.charts[index];
          let existingChart = echarts.getInstanceByDom(chartDom);
          if (existingChart) {
            existingChart.dispose(); // 销毁已有图表实例
          }

          // 初始化新图表
          const chartInstance = echarts.init(chartDom);
          chartInstance.setOption(option);
        });
      });

    },
    resizeCharts() {
      this.chartOptions.forEach((_, index) => {
        const chartInstance = echarts.getInstanceByDom(this.$refs.charts[index]);
        if (chartInstance) {
          chartInstance.resize();
        }
      });
    },
    handleSearch() {
      this.dialogFormVisible = true;
      this.form.name = '';
      this.locationError = ''; // 清除之前的错误信息
    },
    handleEnterKey(event) {
      // 防止表单默认提交行为
      if (event) {
        event.preventDefault();
        event.stopPropagation();
      }
      // 调用查询方法
      this.fetchLocationData();
    },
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
      
      fetch(`http://localhost:3000/location?location=${encodedLocation}`)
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
    },
    getLocation() {
      if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition(
          (position) => {
            const latitude = position.coords.latitude.toFixed(6);
            const longitude = position.coords.longitude.toFixed(6);
            this.myLocation = `${longitude},${latitude}`;
            console.log('this.myLocation:', this.myLocation);
            
          },
          (error) => {
            console.error('获取位置失败:', error);
            this.myLocation = "113.138611,23.050556";
          }
        );
      } else {
        console.error('获取位置失败');
        this.myLocation = "113.138611,23.050556";
      }
    },
  },
};
</script>

<style scoped>
/* 外层容器 - 全屏背景 */
.weather-app {
  min-height: 100vh;
  background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
  padding: 20px;
  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
}

/* 主容器 - 限制最大宽度并居中 */
.weather-container {
  max-width: 1200px;
  margin: 0 auto;
  width: 100%;
}

/* 内容区域 */
.weather-content {
  display: flex;
  flex-direction: column;
  gap: 24px;
}

/* 位置信息区域 */
.location {
  background: #fff;
  border-radius: 12px;
  padding: 24px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.location h2 {
  font-size: 28px;
  margin-bottom: 8px;
  color: #2c3e50;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 12px;
}

.location p {
  color: #7f8c8d;
  font-size: 16px;
  margin: 0;
}

/* 天气摘要卡片 */
.weather-summary {
  border-radius: 12px;
  border: 1px solid rgba(255, 255, 255, 0.2);
  overflow: hidden;
}

.weather-summary .summary {
  padding: 20px;
}

.weather-summary .summary h3 {
  margin: 0 0 12px 0;
  color: #2c3e50;
  font-size: 18px;
  font-weight: 600;
}

.weather-summary .summary span {
  color: #34495e;
  font-size: 15px;
  line-height: 1.6;
}

/* 温馨提示区域 */
.summaries {
  background: #fff;
  border-radius: 12px;
  padding: 24px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
  border: 1px solid rgba(255, 255, 255, 0.2);
}

.summaries h3 {
  margin: 0 0 16px 0;
  color: #2c3e50;
  font-size: 18px;
  font-weight: 600;
}

.summary {
  margin: 12px 0;
  padding: 12px 16px;
  font-weight: 500;
  color: #e74c3c;
  background: #fdf2f2;
  border-left: 4px solid #e74c3c;
  border-radius: 6px;
  cursor: pointer;
  transition: all 0.3s ease;
}

.summary:hover {
  background: #f8d7da;
  transform: translateX(4px);
}

/* 图表网格布局 */
.charts-grid {
  display: grid;
  gap: 24px;
  grid-template-columns: 1fr;
}

/* 大屏幕：2列布局 */
@media (min-width: 1024px) {
  .charts-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}

/* 超大屏幕：保持2列但增加间距 */
@media (min-width: 1400px) {
  .charts-grid {
    gap: 32px;
  }
  
  .weather-app {
    padding: 32px;
  }
}

/* 图表样式 */
.chart {
  width: 100%;
  height: 400px;
  border-radius: 12px;
  background-color: #fff;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
  border: 1px solid rgba(255, 255, 255, 0.2);
  overflow: hidden;
}

/* 错误信息 */
.error {
  color: #e74c3c;
  font-weight: 600;
  background: #fdf2f2;
  padding: 16px 20px;
  border-radius: 8px;
  border-left: 4px solid #e74c3c;
  margin-bottom: 20px;
}

/* 地点查询错误信息 */
.location-error {
  color: #e74c3c;
  font-size: 14px;
  margin-top: 8px;
  display: flex;
  align-items: center;
  gap: 6px;
}

.location-error .el-icon {
  font-size: 16px;
}

/* 平板设备适配 */
@media (max-width: 1023px) and (min-width: 768px) {
  .weather-app {
    padding: 16px;
  }
  
  .chart {
    height: 350px;
  }
}

/* 移动设备适配 */
@media (max-width: 767px) {
  .weather-app {
    padding: 12px;
  }

  .weather-content {
    gap: 16px;
  }

  .location {
    padding: 20px;
  }

  .location h2 {
    font-size: 24px;
    flex-direction: column;
    align-items: flex-start;
    gap: 8px;
  }

  .chart {
    height: 300px;
  }

  .summaries {
    padding: 20px;
  }
}

/* 小屏手机适配 */
@media (max-width: 480px) {
  .weather-app {
    padding: 8px;
  }

  .location {
    padding: 16px;
  }

  .location h2 {
    font-size: 20px;
  }

  .chart {
    height: 280px;
  }

  .summaries {
    padding: 16px;
  }
}
</style>