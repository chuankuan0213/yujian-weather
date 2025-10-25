const axios = require('axios');
const config = require('../config/config');

// 获取天气信息
async function getWeatherData() {
    try {
        // 从数据库获取通知设置
        const weatherSettings = { 
            enabled: true, 
            platforms: ['wechat', 'feishu'],
            location: config.caiyun.location,
            locationName: '佛山南海'
        };
        
        // 使用自定义地区或默认地区
        const location = weatherSettings.location || config.caiyun.location;
        
        const response = await axios.get(`${config.caiyun.apiUrl}${config.caiyun.token}/${location}/hourly?hourlysteps=1`);
        return response.data.result.hourly;
    } catch (error) {
        console.error('获取天气数据失败:', error);
        return null;
    }
}

// 获取指定位置的天气数据
async function getLocationWeather(location, hourlySteps = 10) {
    try {
        const locationToUse = location || config.caiyun.location;
        const response = await axios.get(`${config.caiyun.apiUrl}${config.caiyun.token}/${locationToUse}/hourly?hourlysteps=${hourlySteps}`);
        return response.data;
    } catch (error) {
        console.error('获取位置天气数据失败:', error);
        throw error;
    }
}

module.exports = {
    getWeatherData,
    getLocationWeather
};