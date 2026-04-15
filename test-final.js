const https = require('https');
const BASE_URL = 'xiuxian-lbtj5c1jm-hanson0309s-projects.vercel.app';

function request(method, path, data = null) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: BASE_URL, port: 443, path: path, method: method,
      headers: { 'Content-Type': 'application/json' },
    };
    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', (chunk) => body += chunk);
      res.on('end', () => {
        try { resolve({ status: res.statusCode, data: JSON.parse(body) }); }
        catch (e) { resolve({ status: res.statusCode, data: body.substring(0, 100) }); }
      });
    });
    req.on('error', reject);
    if (data) req.write(JSON.stringify(data));
    req.end();
  });
}

async function runTests() {
  console.log('🧪 测试 Vercel API...\n');
  let passed = 0;
  const tests = [
    ['GET /api', () => request('GET', '/api'), (r) => r.status === 200 && r.data?.success],
    ['POST /api/account/register', () => request('POST', '/api/account/register', { username: `u${Date.now()}`, password: 'test123456', playerName: `P${Date.now()}` }), (r) => r.status === 200 || r.status === 409],
    ['POST /api/account/login', () => request('POST', '/api/account/login', { username: 'test', password: 'wrong' }), (r) => r.status === 401],
    ['POST /api/player/register', () => request('POST', '/api/player/register', { name: `P${Date.now()}`, deviceId: `d${Date.now()}` }), (r) => r.status === 200 && r.data?.success],
    ['GET /api/guild/search', () => request('GET', '/api/guild/search'), (r) => r.status === 200 && r.data?.success],
  ];

  for (const [name, fn, check] of tests) {
    try {
      const r = await fn();
      const ok = check(r);
      console.log(`${ok ? '✅' : '❌'} ${name}: ${r.status} ${r.data?.message || r.data?.error || ''}`);
      if (ok) passed++;
    } catch (e) {
      console.log(`❌ ${name}: ${e.message}`);
    }
  }

  console.log(`\n📊 ${passed}/${tests.length} 通过`);
  if (passed === tests.length) {
    console.log('\n🎉 API 完全正常！');
    console.log(`\n🌐 地址: https://${BASE_URL}`);
    console.log(`📝 更新 Flutter baseUrl: https://${BASE_URL}`);
  }
}

runTests();
