/**
 * 世界BOSS功能测试脚本
 * 用于验证服务器端功能是否正常
 */

const { connectDB, closeDB } = require('./config/database');
const { initializeWorldBoss, getCurrentBossBattle, attackBoss } = require('./controllers/worldBossController');

async function testWorldBoss() {
  console.log('🧪 开始测试世界BOSS功能...\n');

  try {
    // 1. 连接数据库
    console.log('📝 步骤1: 连接数据库');
    await connectDB(process.env.MONGODB_URI);
    console.log('✅ 数据库连接成功\n');

    // 2. 初始化世界BOSS
    console.log('📝 步骤2: 初始化世界BOSS');
    await initializeWorldBoss();
    const initialBattle = getCurrentBossBattle();
    
    if (!initialBattle) {
      throw new Error('BOSS初始化失败');
    }
    
    console.log('✅ BOSS初始化成功');
    console.log(`   BOSS名称: ${initialBattle.boss.name}`);
    console.log(`   BOSS等级: ${initialBattle.boss.level}`);
    console.log(`   初始血量: ${initialBattle.boss.currentHealth}/${initialBattle.boss.maxHealth}\n`);

    // 3. 模拟玩家攻击
    console.log('📝 步骤3: 模拟玩家攻击');
    
    const testPlayers = [
      { id: 'player1', name: '测试玩家A', level: 50, damage: 10000 },
      { id: 'player2', name: '测试玩家B', level: 45, damage: 8000 },
      { id: 'player3', name: '测试玩家C', level: 55, damage: 12000 },
    ];

    for (const player of testPlayers) {
      const result = await attackBoss(player.id, player.name, player.level, player.damage);
      
      if (!result.success) {
        throw new Error(`玩家 ${player.name} 攻击失败: ${result.error}`);
      }
      
      console.log(`✅ ${player.name} 攻击成功，造成 ${player.damage} 伤害`);
      console.log(`   当前血量: ${result.battle.boss.currentHealth}/${result.battle.boss.maxHealth}`);
    }
    console.log('');

    // 4. 检查伤害记录
    console.log('📝 步骤4: 检查伤害记录');
    const currentBattle = getCurrentBossBattle();
    
    if (currentBattle.damageRecords.length !== testPlayers.length) {
      throw new Error(`伤害记录数量不正确: 期望 ${testPlayers.length}, 实际 ${currentBattle.damageRecords.length}`);
    }
    
    console.log('✅ 伤害记录正确');
    console.log('   排行榜:');
    currentBattle.damageRecords
      .sort((a, b) => b.totalDamage - a.totalDamage)
      .forEach((record, index) => {
        console.log(`   ${index + 1}. ${record.playerName} - ${record.totalDamage} 伤害`);
      });
    console.log('');

    // 5. 测试多次攻击
    console.log('📝 步骤5: 测试多次攻击');
    const multiAttackResult = await attackBoss('player1', '测试玩家A', 50, 5000);
    
    if (!multiAttackResult.success) {
      throw new Error('多次攻击失败');
    }
    
    const player1Record = multiAttackResult.battle.damageRecords.find(r => r.playerId === 'player1');
    
    if (player1Record.totalDamage !== 15000) { // 10000 + 5000
      throw new Error(`累计伤害计算错误: 期望 15000, 实际 ${player1Record.totalDamage}`);
    }
    
    if (player1Record.hitCount !== 2) {
      throw new Error(`攻击次数计算错误: 期望 2, 实际 ${player1Record.hitCount}`);
    }
    
    console.log('✅ 多次攻击测试通过');
    console.log(`   玩家A总伤害: ${player1Record.totalDamage}`);
    console.log(`   攻击次数: ${player1Record.hitCount}\n`);

    // 6. 测试BOSS击败（如果需要）
    console.log('📝 步骤6: 测试BOSS击败机制（跳过实际击败）');
    console.log('   提示: 可以手动将BOSS血量打到0来测试击败流程');
    console.log('   当前血量: ' + currentBattle.boss.currentHealth);
    console.log('   需要伤害: ' + currentBattle.boss.currentHealth + ' 才能击败\n');

    // 7. 总结
    console.log('🎉 所有测试通过！\n');
    console.log('📊 测试总结:');
    console.log(`   ✅ BOSS初始化: 成功`);
    console.log(`   ✅ 玩家攻击: 成功 (${testPlayers.length}个玩家)`);
    console.log(`   ✅ 伤害记录: 正确`);
    console.log(`   ✅ 排行榜: 正常`);
    console.log(`   ✅ 多次攻击: 正确\n`);

  } catch (error) {
    console.error('\n❌ 测试失败:', error.message);
    console.error('详细错误:', error);
    process.exit(1);
  } finally {
    // 关闭数据库连接
    await closeDB();
    console.log('👋 数据库连接已关闭');
  }
}

// 运行测试
if (require.main === module) {
  // 加载环境变量
  require('dotenv').config();
  
  if (!process.env.MONGODB_URI) {
    console.error('❌ 请先配置 MONGODB_URI 环境变量');
    process.exit(1);
  }
  
  testWorldBoss()
    .then(() => {
      console.log('\n✅ 测试完成');
      process.exit(0);
    })
    .catch((error) => {
      console.error('\n❌ 测试异常:', error);
      process.exit(1);
    });
}

module.exports = { testWorldBoss };
