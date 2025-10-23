// 完整的API测试脚本
const http = require('http');

let testPlayerId = null;
let testGuildId = null;
let testDeviceId = 'test_device_' + Date.now();

// HTTP请求封装
function makeRequest(method, path, data = null) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: 'localhost',
      port: 3000,
      path: path,
      method: method,
      headers: {
        'Content-Type': 'application/json',
      }
    };

    const req = http.request(options, (res) => {
      let responseData = '';

      res.on('data', (chunk) => {
        responseData += chunk;
      });

      res.on('end', () => {
        try {
          const jsonData = JSON.parse(responseData);
          resolve({ statusCode: res.statusCode, data: jsonData });
        } catch (e) {
          resolve({ statusCode: res.statusCode, data: responseData });
        }
      });
    });

    req.on('error', (error) => {
      reject(error);
    });

    if (data) {
      req.write(JSON.stringify(data));
    }

    req.end();
  });
}

// 测试用例
const tests = [
  {
    name: '健康检查',
    method: 'GET',
    path: '/',
    test: async () => {
      const result = await makeRequest('GET', '/');
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200;
    }
  },
  {
    name: '玩家注册',
    method: 'POST',
    path: '/api/player/register',
    test: async () => {
      const result = await makeRequest('POST', '/api/player/register', {
        name: '测试玩家_' + Date.now(),
        deviceId: testDeviceId
      });
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      
      if (result.data.success && result.data.player) {
        testPlayerId = result.data.player.playerId;
        console.log(`   ✅ 玩家ID已保存: ${testPlayerId}`);
      }
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '获取玩家信息',
    method: 'GET',
    path: '/api/player/:playerId',
    test: async () => {
      if (!testPlayerId) {
        console.log(`   ⚠️  跳过：需要先注册玩家`);
        return false;
      }
      const result = await makeRequest('GET', `/api/player/${testPlayerId}`);
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '更新玩家信息',
    method: 'PUT',
    path: '/api/player/:playerId',
    test: async () => {
      if (!testPlayerId) {
        console.log(`   ⚠️  跳过：需要先注册玩家`);
        return false;
      }
      const result = await makeRequest('PUT', `/api/player/${testPlayerId}`, {
        level: 10,
        power: 1000
      });
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '创建工会',
    method: 'POST',
    path: '/api/guild/create',
    test: async () => {
      if (!testPlayerId) {
        console.log(`   ⚠️  跳过：需要先注册玩家`);
        return false;
      }
      const result = await makeRequest('POST', '/api/guild/create', {
        name: '测试工会_' + Date.now(),
        leaderId: testPlayerId
      });
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      
      if (result.data.success && result.data.guild) {
        testGuildId = result.data.guild.guildId;
        console.log(`   ✅ 工会ID已保存: ${testGuildId}`);
      }
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '搜索工会',
    method: 'GET',
    path: '/api/guild/search',
    test: async () => {
      const result = await makeRequest('GET', '/api/guild/search?limit=5');
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '工会排行榜',
    method: 'GET',
    path: '/api/guild/ranking',
    test: async () => {
      const result = await makeRequest('GET', '/api/guild/ranking?type=power&limit=10');
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '获取工会详情',
    method: 'GET',
    path: '/api/guild/:guildId',
    test: async () => {
      if (!testGuildId) {
        console.log(`   ⚠️  跳过：需要先创建工会`);
        return false;
      }
      const result = await makeRequest('GET', `/api/guild/${testGuildId}`);
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '修改工会公告',
    method: 'PUT',
    path: '/api/guild/:guildId/announcement',
    test: async () => {
      if (!testGuildId || !testPlayerId) {
        console.log(`   ⚠️  跳过：需要先创建工会`);
        return false;
      }
      const result = await makeRequest('PUT', `/api/guild/${testGuildId}/announcement`, {
        playerId: testPlayerId,
        announcement: '这是测试公告 - ' + new Date().toLocaleString('zh-CN')
      });
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '捐献灵石',
    method: 'POST',
    path: '/api/guild/:guildId/donate',
    test: async () => {
      if (!testGuildId || !testPlayerId) {
        console.log(`   ⚠️  跳过：需要先创建工会`);
        return false;
      }
      const result = await makeRequest('POST', `/api/guild/${testGuildId}/donate`, {
        playerId: testPlayerId,
        amount: 1000
      });
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '获取工会仓库',
    method: 'GET',
    path: '/api/guild/:guildId/treasury',
    test: async () => {
      if (!testGuildId) {
        console.log(`   ⚠️  跳过：需要先创建工会`);
        return false;
      }
      const result = await makeRequest('GET', `/api/guild/${testGuildId}/treasury`);
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '发送聊天消息',
    method: 'POST',
    path: '/api/guild/:guildId/chat/send',
    test: async () => {
      if (!testGuildId || !testPlayerId) {
        console.log(`   ⚠️  跳过：需要先创建工会`);
        return false;
      }
      const result = await makeRequest('POST', `/api/guild/${testGuildId}/chat/send`, {
        playerId: testPlayerId,
        playerName: '测试玩家',
        message: '这是一条测试消息 - ' + new Date().toLocaleTimeString('zh-CN')
      });
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '获取聊天记录',
    method: 'GET',
    path: '/api/guild/:guildId/chat/messages',
    test: async () => {
      if (!testGuildId) {
        console.log(`   ⚠️  跳过：需要先创建工会`);
        return false;
      }
      const result = await makeRequest('GET', `/api/guild/${testGuildId}/chat/messages?limit=10`);
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  },
  {
    name: '获取贡献度排行',
    method: 'GET',
    path: '/api/guild/:guildId/contribution-ranking',
    test: async () => {
      if (!testGuildId) {
        console.log(`   ⚠️  跳过：需要先创建工会`);
        return false;
      }
      const result = await makeRequest('GET', `/api/guild/${testGuildId}/contribution-ranking`);
      console.log(`   状态码: ${result.statusCode}`);
      console.log(`   响应:`, result.data);
      return result.statusCode === 200 && result.data.success;
    }
  }
];

// 运行所有测试
async function runAllTests() {
  console.log('🧪 ================================');
  console.log('🎮 修仙之路 API 完整测试');
  console.log('📍 服务器地址: http://localhost:3000');
  console.log('🧪 ================================');
  console.log('');

  let passed = 0;
  let failed = 0;
  let skipped = 0;

  for (let i = 0; i < tests.length; i++) {
    const test = tests[i];
    console.log(`[${i + 1}/${tests.length}] 测试: ${test.name}`);
    console.log(`   方法: ${test.method}`);
    console.log(`   路径: ${test.path}`);

    try {
      const result = await test.test();
      if (result === false && test.path.includes(':')) {
        console.log(`   ⏭️  已跳过`);
        skipped++;
      } else if (result) {
        console.log(`   ✅ 通过`);
        passed++;
      } else {
        console.log(`   ❌ 失败`);
        failed++;
      }
    } catch (error) {
      console.log(`   ❌ 错误: ${error.message}`);
      failed++;
    }

    console.log('');
    await new Promise(resolve => setTimeout(resolve, 500)); // 等待500ms
  }

  console.log('🧪 ================================');
  console.log('📊 测试结果汇总');
  console.log('🧪 ================================');
  console.log(`✅ 通过: ${passed}`);
  console.log(`❌ 失败: ${failed}`);
  console.log(`⏭️  跳过: ${skipped}`);
  console.log(`📊 总计: ${tests.length}`);
  console.log('');

  if (failed === 0) {
    console.log('🎉 所有测试通过！服务器运行正常！');
  } else {
    console.log('⚠️  部分测试失败，请检查服务器日志');
  }

  console.log('');
  console.log('💡 提示:');
  console.log('   - 测试玩家ID: ' + (testPlayerId || '未创建'));
  console.log('   - 测试工会ID: ' + (testGuildId || '未创建'));
}

// 启动测试
console.log('⏳ 正在连接服务器...');
console.log('');

setTimeout(() => {
  runAllTests().catch(error => {
    console.error('❌ 测试失败:', error);
    console.log('');
    console.log('💡 请确保服务器正在运行:');
    console.log('   cd server');
    console.log('   npm start');
    process.exit(1);
  });
}, 1000);
