/**
 * 测试已部署的 Vercel API
 */

const https = require('https');

const BASE_URL = 'xiuxian-8ln00tr57-hanson0309s-projects.vercel.app';

function request(method, path, data = null) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: BASE_URL,
      port: 443,
      path: path,
      method: method,
      headers: {
        'Content-Type': 'application/json',
      },
    };

    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', (chunk) => body += chunk);
      res.on('end', () => {
        try {
          const json = JSON.parse(body);
          resolve({ status: res.statusCode, data: json });
        } catch (e) {
          resolve({ status: res.statusCode, data: body });
        }
      });
    });

    req.on('error', reject);
    if (data) req.write(JSON.stringify(data));
    req.end();
  });
}

async function runTests() {
  console.log('🧪 测试 Vercel 部署的 API...\n');
  console.log(`Base URL: https://${BASE_URL}\n`);

  const tests = [];

  // Test 1: 根端点
  tests.push(async () => {
    console.log('Test 1: GET /api');
    const result = await request('GET', '/api');
    console.log(`  Status: ${result.status}`);
    console.log(`  Message: ${result.data?.message || result.data}`);
    if (result.status === 200 && result.data?.success) {
      console.log('  ✅ 通过\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // Test 2: 账号注册
  tests.push(async () => {
    console.log('Test 2: POST /api/account/register');
    const uniqueId = Date.now();
    const result = await request('POST', '/api/account/register', {
      username: `test_${uniqueId}`,
      password: 'test123456',
      playerName: `测试玩家${uniqueId}`,
    });
    console.log(`  Status: ${result.status}`);
    console.log(`  Response: ${JSON.stringify(result.data).substring(0, 150)}`);
    if (result.status === 200 && result.data?.success) {
      console.log('  ✅ 通过\n');
      return true;
    } else if (result.status === 409) {
      console.log('  ⚠️  用户名已存在（正常）\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // Test 3: 账号登录（错误密码）
  tests.push(async () => {
    console.log('Test 3: POST /api/account/login (错误密码)');
    const result = await request('POST', '/api/account/login', {
      username: 'test_user',
      password: 'wrong_password',
    });
    console.log(`  Status: ${result.status}`);
    console.log(`  Error: ${result.data?.error || 'N/A'}`);
    if (result.status === 401) {
      console.log('  ✅ 通过（正确返回401）\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // Test 4: 玩家注册
  tests.push(async () => {
    console.log('Test 4: POST /api/player/register');
    const uniqueId = Date.now();
    const result = await request('POST', '/api/player/register', {
      name: `玩家${uniqueId}`,
      deviceId: `device_${uniqueId}`,
    });
    console.log(`  Status: ${result.status}`);
    console.log(`  Response: ${JSON.stringify(result.data).substring(0, 150)}`);
    if (result.status === 200 && result.data?.success) {
      console.log('  ✅ 通过\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // Test 5: 工会搜索
  tests.push(async () => {
    console.log('Test 5: GET /api/guild/search');
    const result = await request('GET', '/api/guild/search?page=1&limit=5');
    console.log(`  Status: ${result.status}`);
    console.log(`  Guilds count: ${result.data?.guilds?.length || 0}`);
    if (result.status === 200 && result.data?.success) {
      console.log('  ✅ 通过\n');
      return true;
    } else {
      console.log('  ❌ 失败\n');
      return false;
    }
  });

  // Test 6: 工会排行
  tests.push(async () => {
    console.log('Test 6: GET /api/guild/ranking');
    const result = await request('GET', '/api/guild/ranking?type=power&limit=5');
    console.log(`  Status: ${result.status}`);
    if (result.status === 200 && result.data?.success) {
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
      console.error(`  ❌ 测试异常: ${err.message}\n`);
      failed++;
    }
  }

  console.log('='.repeat(50));
  console.log(`📊 测试结果: ${passed} 通过, ${failed} 失败`);
  console.log('='.repeat(50));

  if (failed === 0) {
    console.log('\n🎉 全部通过！API 部署成功！');
  }

  process.exit(failed > 0 ? 1 : 0);
}

runTests().catch(err => {
  console.error('测试运行失败:', err);
  process.exit(1);
});
