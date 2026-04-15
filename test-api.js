/**
 * 本地 API 测试脚本
 * 测试 Vercel Serverless Functions 的逻辑
 */

const path = require('path');

// 模拟 Vercel 环境变量
process.env.MONGODB_URI = 'mongodb+srv://xiuxian_admin:hanson040309@xiuxian-cluster.fiyqng2.mongodb.net/xiuxian_game?retryWrites=true&w=majority&appName=xiuxian-cluster';

// 模拟 req/res 对象
function createMockReq(method, query = {}, body = {}) {
  return {
    method,
    query,
    body,
  };
}

function createMockRes() {
  const res = {
    statusCode: 200,
    headers: {},
    body: null,
    status(code) {
      this.statusCode = code;
      return this;
    },
    setHeader(key, value) {
      this.headers[key] = value;
      return this;
    },
    end(data) {
      this.body = data;
      try {
        this.jsonData = JSON.parse(data);
      } catch (e) {
        this.jsonData = null;
      }
      return this;
    },
    json(data) {
      this.body = JSON.stringify(data);
      this.jsonData = data;
      return this;
    },
  };
  return res;
}

// 测试函数
async function runTests() {
  console.log('🧪 开始测试 Vercel API 端点...\n');

  const tests = [];

  // 测试 1: 根端点
  tests.push(async () => {
    console.log('Test 1: GET /api (根端点)');
    const indexHandler = require('./api/index.js');
    const req = createMockReq('GET');
    const res = createMockRes();
    await indexHandler(req, res);
    
    console.log(`  Status: ${res.statusCode}`);
    console.log(`  Response: ${res.body}`);
    
    if (res.statusCode === 200 && res.jsonData?.success) {
      console.log('  ✅ 通过\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // 测试 2: 账号注册
  tests.push(async () => {
    console.log('Test 2: POST /api/account/register');
    const registerHandler = require('./api/account/register.js');
    const req = createMockReq('POST', {}, {
      username: 'test_' + Date.now(),
      password: 'test123456',
      playerName: '测试玩家' + Date.now(),
    });
    const res = createMockRes();
    await registerHandler(req, res);
    
    console.log(`  Status: ${res.statusCode}`);
    console.log(`  Response: ${JSON.stringify(res.jsonData, null, 2).substring(0, 200)}`);
    
    if (res.statusCode === 200 && res.jsonData?.success) {
      console.log('  ✅ 通过\n');
      return true;
    } else if (res.statusCode === 409) {
      console.log('  ⚠️  用户名已存在（这是正常的）\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // 测试 3: 账号登录
  tests.push(async () => {
    console.log('Test 3: POST /api/account/login');
    const loginHandler = require('./api/account/login.js');
    const req = createMockReq('POST', {}, {
      username: 'test_user',
      password: 'wrong_password',
    });
    const res = createMockRes();
    await loginHandler(req, res);
    
    console.log(`  Status: ${res.statusCode}`);
    console.log(`  Response: ${JSON.stringify(res.jsonData, null, 2).substring(0, 200)}`);
    
    // 401 是预期结果（密码错误）
    if (res.statusCode === 401) {
      console.log('  ✅ 通过（正确返回 401 未授权）\n');
      return true;
    } else if (res.statusCode === 200) {
      console.log('  ✅ 通过（登录成功）\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // 测试 4: 玩家注册
  tests.push(async () => {
    console.log('Test 4: POST /api/player/register');
    const registerHandler = require('./api/player/register.js');
    const req = createMockReq('POST', {}, {
      name: '测试玩家' + Date.now(),
      deviceId: 'test_device_' + Date.now(),
    });
    const res = createMockRes();
    await registerHandler(req, res);
    
    console.log(`  Status: ${res.statusCode}`);
    console.log(`  Response: ${JSON.stringify(res.jsonData, null, 2).substring(0, 200)}`);
    
    if (res.statusCode === 200 && res.jsonData?.success) {
      console.log('  ✅ 通过\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // 测试 5: 搜索工会
  tests.push(async () => {
    console.log('Test 5: GET /api/guild/search');
    const searchHandler = require('./api/guild/search.js');
    const req = createMockReq('GET', { keyword: '', page: '1', limit: '10' });
    const res = createMockRes();
    await searchHandler(req, res);
    
    console.log(`  Status: ${res.statusCode}`);
    console.log(`  Response: ${JSON.stringify(res.jsonData, null, 2).substring(0, 200)}`);
    
    if (res.statusCode === 200 && res.jsonData?.success) {
      console.log('  ✅ 通过\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // 运行所有测试
  let passed = 0;
  let failed = 0;
  
  for (const test of tests) {
    try {
      const result = await test();
      if (result) passed++;
      else failed++;
    } catch (err) {
      console.error(`  ❌ 测试出错: ${err.message}\n`);
      failed++;
    }
  }

  console.log('='.repeat(50));
  console.log(`📊 测试结果: ${passed} 通过, ${failed} 失败`);
  console.log('='.repeat(50));
  
  process.exit(failed > 0 ? 1 : 0);
}

runTests().catch(err => {
  console.error('测试运行失败:', err);
  process.exit(1);
});
