#!/usr/bin/env node

const fs = require('fs');
const path = require('path');

console.log('🔍 Cloudflare部署验证检查\n');

// 检查文件是否存在
function checkFile(filePath, description) {
  const exists = fs.existsSync(filePath);
  console.log(`${exists ? '✅' : '❌'} ${description}: ${filePath}`);
  return exists;
}

// 检查目录是否存在
function checkDirectory(dirPath, description) {
  const exists = fs.existsSync(dirPath) && fs.statSync(dirPath).isDirectory();
  console.log(`${exists ? '✅' : '❌'} ${description}: ${dirPath}`);
  return exists;
}

let allChecksPass = true;

console.log('📁 检查项目结构:');
allChecksPass &= checkDirectory('./workers', 'Cloudflare Workers目录');
allChecksPass &= checkDirectory('./fed', '前端项目目录');
allChecksPass &= checkDirectory('./fed/dist', '前端构建输出目录');

console.log('\n📄 检查Cloudflare Workers文件:');
allChecksPass &= checkFile('./workers/src/worker.js', 'Workers主文件');
allChecksPass &= checkFile('./workers/wrangler.toml', 'Wrangler配置文件');
allChecksPass &= checkFile('./workers/package.json', 'Workers package.json');

console.log('\n📄 检查前端配置文件:');
allChecksPass &= checkFile('./fed/src/config.js', '前端API配置文件');
allChecksPass &= checkFile('./fed/.env.development', '开发环境配置');
allChecksPass &= checkFile('./fed/.env.production', '生产环境配置');
allChecksPass &= checkFile('./fed/vue.config.js', 'Vue构建配置');
allChecksPass &= checkFile('./fed/public/_headers', 'Cloudflare Pages头部配置');
allChecksPass &= checkFile('./fed/public/_redirects', 'Cloudflare Pages重定向配置');

console.log('\n📄 检查部署文件:');
allChecksPass &= checkFile('./deploy-to-cloudflare.sh', '部署脚本');
allChecksPass &= checkFile('./.env.example', '环境变量示例文件');
allChecksPass &= checkFile('./README.md', '项目说明文档');

console.log('\n📦 检查前端构建文件:');
if (fs.existsSync('./fed/dist')) {
  allChecksPass &= checkFile('./fed/dist/index.html', '前端入口文件');
  allChecksPass &= checkDirectory('./fed/dist/static', '静态资源目录');
} else {
  console.log('❌ 前端尚未构建，请运行: cd fed && npm run build:prod');
  allChecksPass = false;
}

console.log('\n🔧 检查配置内容:');

// 检查config.js内容
try {
  const configContent = fs.readFileSync('./fed/src/config.js', 'utf8');
  if (configContent.includes('API_BASE_URL') && configContent.includes('process.env.VUE_APP_API_BASE_URL')) {
    console.log('✅ 前端API配置正确');
  } else {
    console.log('❌ 前端API配置有问题');
    allChecksPass = false;
  }
} catch (error) {
  console.log('❌ 无法读取前端配置文件');
  allChecksPass = false;
}

// 检查环境变量文件
try {
  const envProd = fs.readFileSync('./fed/.env.production', 'utf8');
  if (envProd.includes('VUE_APP_API_BASE_URL') && envProd.includes('workers.dev')) {
    console.log('✅ 生产环境配置正确');
  } else {
    console.log('❌ 生产环境配置需要更新');
    allChecksPass = false;
  }
} catch (error) {
  console.log('❌ 无法读取生产环境配置');
  allChecksPass = false;
}

console.log('\n📊 验证结果:');
if (allChecksPass) {
  console.log('🎉 所有检查通过！项目已准备好部署到Cloudflare');
  console.log('\n📋 下一步操作:');
  console.log('1. 复制 .env.example 为 .env 并填入真实的API密钥');
  console.log('2. 运行 ./deploy-to-cloudflare.sh 进行自动部署');
  console.log('3. 或者按照 README.md 中的手动部署步骤操作');
} else {
  console.log('❌ 部分检查失败，请修复上述问题后重新验证');
  process.exit(1);
}

console.log('\n🔗 相关链接:');
console.log('- Cloudflare Workers: https://workers.cloudflare.com/');
console.log('- Cloudflare Pages: https://pages.cloudflare.com/');
console.log('- Wrangler CLI: https://developers.cloudflare.com/workers/wrangler/');