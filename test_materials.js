/**
 * 材料系统测试脚本
 * 测试材料的保存和加载功能
 */

const https = require('https');

// 配置
const PRODUCTION_URL = 'https://xiuxian-git-main-hanson0309s-projects.vercel.app';
const PREVIEW_URL = 'https://xiuxian-389gcjht6-hanson0309s-projects.vercel.app';

// 测试用的玩家ID（使用你的实际玩家ID）
const TEST_PLAYER_ID = 'cfedcb6b-3b78-4bd8-b0ef-b91124336ef0';

// 颜色输出
const colors = {
  reset: '\x1b[0m',
  green: '\x1b[32m',
  red: '\x1b[31m',
  yellow: '\x1b[33m',
  blue: '\x1b[34m',
  cyan: '\x1b[36m',
};

function log(message, color = 'reset') {
  console.log(`${colors[color]}${message}${colors.reset}`);
}

// HTTP 请求封装
function makeRequest(url, options = {}) {
  return new Promise((resolve, reject) => {
    const req = https.request(url, options, (res) => {
      let data = '';
      res.on('data', (chunk) => data += chunk);
      res.on('end', () => {
        try {
          resolve({
            statusCode: res.statusCode,
            data: JSON.parse(data),
          });
        } catch (e) {
          resolve({
            statusCode: res.statusCode,
            data: data,
          });
        }
      });
    });

    req.on('error', reject);

    if (options.body) {
      req.write(JSON.stringify(options.body));
    }

    req.end();
  });
}

// 测试1：检查服务器是否在线（通过获取玩家信息）
async function testServerHealth(baseUrl) {
  log(`\n📡 测试服务器健康状态: ${baseUrl}`, 'cyan');

  try {
    const response = await makeRequest(`${baseUrl}/api/player/${TEST_PLAYER_ID}`);

    if (response.statusCode === 200 || response.statusCode === 404) {
      log('✅ 服务器在线', 'green');
      return true;
    } else {
      log(`❌ 服务器响应异常: ${response.statusCode}`, 'red');
      return false;
    }
  } catch (error) {
    log(`❌ 服务器连接失败: ${error.message}`, 'red');
    return false;
  }
}

// 测试2：获取玩家信息，检查是否包含 materials 字段
async function testGetPlayerInfo(baseUrl) {
  log(`\n📥 测试获取玩家信息: ${baseUrl}`, 'cyan');

  try {
    const response = await makeRequest(`${baseUrl}/api/player/${TEST_PLAYER_ID}`);

    if (response.statusCode === 200) {
      const player = response.data.player;

      log('✅ 成功获取玩家信息', 'green');
      log(`   玩家: ${player.name}`, 'blue');
      log(`   等级: ${player.level}`, 'blue');

      // 检查 materials 字段
      if (player.hasOwnProperty('materials')) {
        log('✅ materials 字段存在', 'green');
        log(`   材料种类: ${Object.keys(player.materials).length}`, 'blue');

        if (Object.keys(player.materials).length > 0) {
          log('   材料列表:', 'blue');
          for (const [id, count] of Object.entries(player.materials)) {
            log(`     - ${id}: ${count}`, 'blue');
          }
        } else {
          log('   ⚠️  材料背包为空', 'yellow');
        }

        return true;
      } else {
        log('❌ materials 字段不存在！', 'red');
        log('   返回的字段:', 'yellow');
        log(`   ${Object.keys(player).join(', ')}`, 'yellow');
        return false;
      }
    } else {
      log(`❌ 获取玩家信息失败: ${response.statusCode}`, 'red');
      return false;
    }
  } catch (error) {
    log(`❌ 请求失败: ${error.message}`, 'red');
    return false;
  }
}

// 测试3：批量更新玩家数据，添加测试材料
async function testBatchUpdate(baseUrl) {
  log(`\n📤 测试批量更新（添加测试材料）: ${baseUrl}`, 'cyan');

  const testMaterials = {
    'beast_hide': 5,
    'spirit_stone_fragment': 10,
    'elemental_essence': 3,
  };

  try {
    const response = await makeRequest(`${baseUrl}/api/player/${TEST_PLAYER_ID}/batch-update`, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: {
        materials: testMaterials,
        timestamp: new Date().toISOString(),
      },
    });

    if (response.statusCode === 200) {
      log('✅ 批量更新成功', 'green');
      log('   测试材料已添加:', 'blue');
      for (const [id, count] of Object.entries(testMaterials)) {
        log(`     - ${id}: ${count}`, 'blue');
      }
      return true;
    } else {
      log(`❌ 批量更新失败: ${response.statusCode}`, 'red');
      log(`   响应: ${JSON.stringify(response.data)}`, 'yellow');
      return false;
    }
  } catch (error) {
    log(`❌ 请求失败: ${error.message}`, 'red');
    return false;
  }
}

// 测试4：再次获取玩家信息，验证材料是否保存
async function testVerifyMaterials(baseUrl) {
  log(`\n🔍 验证材料是否保存: ${baseUrl}`, 'cyan');

  // 等待1秒，确保数据库已更新
  await new Promise(resolve => setTimeout(resolve, 1000));

  try {
    const response = await makeRequest(`${baseUrl}/api/player/${TEST_PLAYER_ID}`);

    if (response.statusCode === 200) {
      const player = response.data.player;

      if (player.materials && Object.keys(player.materials).length > 0) {
        log('✅ 材料保存成功！', 'green');
        log('   当前材料:', 'blue');
        for (const [id, count] of Object.entries(player.materials)) {
          log(`     - ${id}: ${count}`, 'blue');
        }
        return true;
      } else {
        log('❌ 材料未保存或为空', 'red');
        return false;
      }
    } else {
      log(`❌ 获取玩家信息失败: ${response.statusCode}`, 'red');
      return false;
    }
  } catch (error) {
    log(`❌ 请求失败: ${error.message}`, 'red');
    return false;
  }
}

// 主测试流程
async function runTests() {
  log('='.repeat(60), 'cyan');
  log('材料系统测试脚本', 'cyan');
  log('='.repeat(60), 'cyan');

  // 测试生产环境
  log('\n🎯 测试生产环境', 'yellow');
  const prodHealthy = await testServerHealth(PRODUCTION_URL);

  if (prodHealthy) {
    const prodHasMaterials = await testGetPlayerInfo(PRODUCTION_URL);

    if (!prodHasMaterials) {
      log('\n⚠️  生产环境缺少 materials 字段，尝试添加测试数据...', 'yellow');
      await testBatchUpdate(PRODUCTION_URL);
      await testVerifyMaterials(PRODUCTION_URL);
    }
  }

  // 测试预览环境
  log('\n🎯 测试预览环境', 'yellow');
  const previewHealthy = await testServerHealth(PREVIEW_URL);

  if (previewHealthy) {
    const previewHasMaterials = await testGetPlayerInfo(PREVIEW_URL);

    if (!previewHasMaterials) {
      log('\n⚠️  预览环境缺少 materials 字段，尝试添加测试数据...', 'yellow');
      await testBatchUpdate(PREVIEW_URL);
      await testVerifyMaterials(PREVIEW_URL);
    }
  }

  // 总结
  log('\n' + '='.repeat(60), 'cyan');
  log('测试完成', 'cyan');
  log('='.repeat(60), 'cyan');

  if (prodHealthy) {
    log('\n✅ 生产环境可用: ' + PRODUCTION_URL, 'green');
  } else {
    log('\n❌ 生产环境不可用: ' + PRODUCTION_URL, 'red');
  }

  if (previewHealthy) {
    log('✅ 预览环境可用: ' + PREVIEW_URL, 'green');
  } else {
    log('❌ 预览环境不可用: ' + PREVIEW_URL, 'red');
  }

  log('\n💡 建议:', 'yellow');
  log('   1. 确保使用生产环境 URL: ' + PRODUCTION_URL, 'yellow');
  log('   2. 检查 Vercel 部署状态，确保最新代码已部署', 'yellow');
  log('   3. 如果材料仍然丢失，检查客户端是否正确发送 materials 字段', 'yellow');
}

// 运行测试
runTests().catch(error => {
  log(`\n❌ 测试失败: ${error.message}`, 'red');
  console.error(error);
  process.exit(1);
});
