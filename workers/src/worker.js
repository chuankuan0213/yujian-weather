/**
 * 天气应用 Cloudflare Workers 实现
 * 将原有的Express.js后端转换为Cloudflare Workers
 */

// CORS头部配置
const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  'Access-Control-Max-Age': '86400',
};

// 处理CORS预检请求
function handleCORS(request) {
  if (request.method === 'OPTIONS') {
    return new Response(null, {
      status: 200,
      headers: corsHeaders,
    });
  }
  return null;
}

// 添加CORS头部到响应
function addCORSHeaders(response) {
  const newResponse = new Response(response.body, response);
  Object.keys(corsHeaders).forEach(key => {
    newResponse.headers.set(key, corsHeaders[key]);
  });
  return newResponse;
}

// 天气数据查询处理器
async function handleWeatherProxy(request, env) {
  try {
    const url = new URL(request.url);
    const myLocation = url.searchParams.get('myLocation');
    
    if (!myLocation) {
      return new Response(JSON.stringify({ 
        error: '缺少位置参数' 
      }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' }
      });
    }

    console.log('查询位置:', myLocation);

    // 调用彩云天气API
    const weatherResponse = await fetch(
      `https://api.caiyunapp.com/v2.6/${env.CAIYUN_API_TOKEN}/${myLocation}/hourly?hourlysteps=10`,
      {
        method: 'GET',
        headers: {
          'Content-Type': 'application/json',
        },
      }
    );

    if (!weatherResponse.ok) {
      throw new Error(`天气API调用失败: ${weatherResponse.status}`);
    }

    const weatherData = await weatherResponse.json();
    
    console.log('天气数据获取成功');

    return new Response(JSON.stringify(weatherData), {
      status: 200,
      headers: { 'Content-Type': 'application/json' }
    });

  } catch (error) {
    console.error('天气查询错误:', error);
    
    return new Response(JSON.stringify({ 
      error: '获取天气数据失败',
      message: error.message 
    }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' }
    });
  }
}

// 地理位置查询处理器
async function handleLocationQuery(request, env) {
  try {
    const url = new URL(request.url);
    const location = url.searchParams.get('location');
    
    if (!location) {
      return new Response(JSON.stringify({ 
        error: '缺少地点参数' 
      }), {
        status: 400,
        headers: { 'Content-Type': 'application/json' }
      });
    }

    console.log('查询地点:', location);

    // 调用高德地图API进行地理编码
    const geocodeResponse = await fetch(
      `https://restapi.amap.com/v3/geocode/geo?address=${encodeURIComponent(location)}&output=JSON&key=${env.AMAP_API_KEY}`,
      {
        method: 'GET',
        headers: {
          'Content-Type': 'application/json',
        },
      }
    );

    if (!geocodeResponse.ok) {
      throw new Error(`地理编码API调用失败: ${geocodeResponse.status}`);
    }

    const geocodeData = await geocodeResponse.json();
    
    // 检查返回的数据格式
    if (!geocodeData.geocodes || !Array.isArray(geocodeData.geocodes) || geocodeData.geocodes.length === 0) {
      return new Response(JSON.stringify({ 
        error: '未找到该地点' 
      }), {
        status: 404,
        headers: { 'Content-Type': 'application/json' }
      });
    }

    const firstResult = geocodeData.geocodes[0];
    console.log('地理编码结果:', firstResult);

    return new Response(JSON.stringify(firstResult), {
      status: 200,
      headers: { 'Content-Type': 'application/json' }
    });

  } catch (error) {
    console.error('地理位置查询错误:', error);
    
    return new Response(JSON.stringify({ 
      error: '获取地点信息失败',
      message: error.message 
    }), {
      status: 500,
      headers: { 'Content-Type': 'application/json' }
    });
  }
}

// 健康检查处理器
async function handleHealthCheck() {
  return new Response(JSON.stringify({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    service: 'weather-api'
  }), {
    status: 200,
    headers: { 'Content-Type': 'application/json' }
  });
}

// 主要的fetch处理器
export default {
  async fetch(request, env, ctx) {
    // 处理CORS预检请求
    const corsResponse = handleCORS(request);
    if (corsResponse) {
      return corsResponse;
    }

    const url = new URL(request.url);
    const pathname = url.pathname;

    console.log(`收到请求: ${request.method} ${pathname}`);

    let response;

    try {
      // 路由处理
      switch (pathname) {
        case '/proxy':
          response = await handleWeatherProxy(request, env);
          break;
          
        case '/location':
          response = await handleLocationQuery(request, env);
          break;
          
        case '/health':
          response = await handleHealthCheck();
          break;
          
        default:
          response = new Response(JSON.stringify({ 
            error: '路由不存在',
            availableRoutes: ['/proxy', '/location', '/health']
          }), {
            status: 404,
            headers: { 'Content-Type': 'application/json' }
          });
      }

      // 添加CORS头部
      return addCORSHeaders(response);

    } catch (error) {
      console.error('请求处理错误:', error);
      
      const errorResponse = new Response(JSON.stringify({ 
        error: '服务器内部错误',
        message: error.message 
      }), {
        status: 500,
        headers: { 'Content-Type': 'application/json' }
      });

      return addCORSHeaders(errorResponse);
    }
  },
};

/**
 * 部署说明:
 * 
 * 1. 安装Wrangler CLI:
 *    npm install -g wrangler
 * 
 * 2. 登录Cloudflare:
 *    wrangler login
 * 
 * 3. 创建新的Workers项目:
 *    wrangler init weather-api
 * 
 * 4. 将此代码复制到 src/worker.js
 * 
 * 5. 配置wrangler.toml:
 *    name = "weather-api"
 *    main = "src/worker.js"
 *    compatibility_date = "2023-12-01"
 * 
 * 6. 设置环境变量:
 *    wrangler secret put CAIYUN_API_TOKEN
 *    wrangler secret put AMAP_API_KEY
 * 
 * 7. 部署:
 *    wrangler publish
 * 
 * 8. 测试部署:
 *    curl https://weather-api.your-subdomain.workers.dev/health
 */