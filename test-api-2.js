const https = require('https');

const BASE_URL = 'xiuxian-etkorr7ft-hanson0309s-projects.vercel.app';

function request(method, path, data = null) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: BASE_URL,
      port: 443,
      path: path,
      method: method,
      headers: { 'Content-Type': 'application/json' },
    };

    const req = https.request(options, (res) => {
      let body = '';
      res.on('data', (chunk) => body += chunk);
      res.on('end', () => {
        try {
          const json = JSON.parse(body);
          resolve({ status: res.statusCode, data: json });
        } catch (e) {
          resolve({ status: res.statusCode, data: body.substring(0, 200) });
        }
      });
    });

    req.on('error', reject);
    if (data) req.write(JSON.stringify(data));
    req.end();
  });
}

async function runTests() {
  console.log('🧪 测试 Vercel API...\n');
  console.log(`URL: https://${BASE_URL}\n`);

  const tests = [
    async () => {
      console.log('1. GET /api');
      const r = await request('GET', '/api');
      console.log(`   Status: ${r.status}, Success: ${r.data?.success}`);
      return r.status === 200 && r.data?.success;
    },
    async () => {
      console.log('2. POST /api/account/register');
      const r = await request('POST', '/api/account/register', {
        username: `t${Date.now()}`,
        password: 'test123456',
        playerName: `Player${Date.now()}`,
      });
      console.log(`   Status: ${r.status}, Success: ${r.data?.success || r.data?.error}`);
      return r.status === 200 || r.status === 409;
    },
    async () => {
      console.log('3. POST /api/account/login');
      const r = await request('POST', '/api/account/login', {
        username: 'test',
        password: 'wrong',
      });
      console.log(`   Status: ${r.status} (expect 401)`);
      return r.status === 401;
    },
    async () => {
      console.log('4. POST /api/player/register');
      const r = await request('POST', '/api/player/register', {
        name: `P${Date.now()}`,
        deviceId: `d${Date.now()}`,
      });
      console.log(`   Status: ${r.status}, Success: ${r.data?.success}`);
      return r.status === 200 && r.data?.success;
    },
    async () => {
      console.log('5. GET /api/guild/search');
      const r = await request('GET', '/api/guild/search');
      console.log(`   Status: ${r.status}, Guilds: ${r.data?.guilds?.length ?? 'N/A'}`);
      return r.status === 200 && r.data?.success;
    },
  ];

  let passed = 0;
  for (const test of tests) {
    try {
      const ok = await test();
      console.log(ok ? '   ✅\n' : '   ❌\n');
      if (ok) passed++;
    } catch (e) {
      console.log(`   ❌ Error: ${e.message}\n`);
    }
  }

  console.log(`📊 结果: ${passed}/${tests.length} 通过`);
  process.exit(passed === tests.length ? 0 : 1);
}

runTests();
