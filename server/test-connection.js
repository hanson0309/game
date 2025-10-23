// 测试服务器连接的脚本
const http = require('http');

const testEndpoints = [
  { method: 'GET', path: '/', name: '健康检查' },
  { 
    method: 'POST', 
    path: '/api/player/register', 
    name: '玩家注册',
    data: JSON.stringify({
      name: '测试玩家',
      deviceId: 'test_device_' + Date.now()
    })
  }
];

function testEndpoint(endpoint) {
  return new Promise((resolve, reject) => {
    const options = {
      hostname: 'localhost',
      port: 3000,
      path: endpoint.path,
      method: endpoint.method,
      headers: {
        'Content-Type': 'application/json',
      }
    };

    const req = http.request(options, (res) => {
      let data = '';

      res.on('data', (chunk) => {
        data += chunk;
      });

      res.on('end', () => {
        try {
          const jsonData = JSON.parse(data);
          console.log(`✅ ${endpoint.name} - 成功`);
          console.log(`   状态码: ${res.statusCode}`);
          console.log(`   响应:`, jsonData);
          console.log('');
          resolve(jsonData);
        } catch (e) {
          console.log(`⚠️  ${endpoint.name} - 响应不是JSON`);
          console.log(`   状态码: ${res.statusCode}`);
          console.log(`   响应:`, data);
          console.log('');
          resolve(data);
        }
      });
    });

    req.on('error', (error) => {
      console.log(`❌ ${endpoint.name} - 失败`);
      console.log(`   错误: ${error.message}`);
      console.log('');
      reject(error);
    });

    if (endpoint.data) {
      req.write(endpoint.data);
    }

    req.end();
  });
}

async function runTests() {
  console.log('🧪 开始测试服务器连接...');
  console.log('📍 服务器地址: http://localhost:3000');
  console.log('');

  for (const endpoint of testEndpoints) {
    try {
      await testEndpoint(endpoint);
      await new Promise(resolve => setTimeout(resolve, 500)); // 等待500ms
    } catch (error) {
      console.log('💡 提示: 请确保服务器正在运行 (npm start)');
      process.exit(1);
    }
  }

  console.log('🎉 所有测试完成！');
}

runTests();
