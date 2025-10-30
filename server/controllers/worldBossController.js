const { getCollection } = require('../config/database');
const { v4: uuidv4 } = require('uuid');

/**
 * 世界BOSS控制器
 */

// 当前活跃的世界BOSS战斗
let currentBossBattle = null;

/**
 * 初始化世界BOSS
 */
async function initializeWorldBoss() {
  try {
    const bossesCollection = getCollection('world_bosses');
    
    // 检查是否有活跃的BOSS
    const activeBoss = await bossesCollection.findOne({ isActive: true });
    
    if (activeBoss) {
      currentBossBattle = activeBoss;
      console.log(`🐉 恢复活跃的世界BOSS: ${activeBoss.boss.name}`);
    } else {
      // 创建新的世界BOSS
      await spawnNewBoss();
    }
  } catch (error) {
    console.error('❌ 初始化世界BOSS失败:', error);
  }
}

/**
 * 生成新的世界BOSS
 */
async function spawnNewBoss() {
  try {
    const bossesCollection = getCollection('world_bosses');
    
    // 预定义的BOSS列表
    const bossList = [
      {
        bossId: 'boss_ancient_dragon',
        name: '远古神龙',
        description: '沉睡万年的远古神龙，拥有毁天灭地的力量',
        level: 50,
        maxHealth: 1000000,
        currentHealth: 1000000,
        attack: 5000,
        defense: 2000,
        imagePath: 'assets/images/bosses/dragon.png',
        rewards: {
          exp: 50000,
          spiritStones: 10000,
          items: 5,
        },
      },
      {
        bossId: 'boss_demon_lord',
        name: '魔界之主',
        description: '来自魔界的恐怖存在，掌控黑暗力量',
        level: 60,
        maxHealth: 1500000,
        currentHealth: 1500000,
        attack: 6000,
        defense: 2500,
        imagePath: 'assets/images/bosses/demon.png',
        rewards: {
          exp: 75000,
          spiritStones: 15000,
          items: 8,
        },
      },
      {
        bossId: 'boss_phoenix',
        name: '不死火凤',
        description: '涅槃重生的神鸟，掌控火焰与重生之力',
        level: 70,
        maxHealth: 2000000,
        currentHealth: 2000000,
        attack: 7000,
        defense: 3000,
        imagePath: 'assets/images/bosses/phoenix.png',
        rewards: {
          exp: 100000,
          spiritStones: 20000,
          items: 10,
        },
      },
    ];
    
    // 随机选择一个BOSS
    const randomBoss = bossList[Math.floor(Math.random() * bossList.length)];
    
    // 创建战斗记录
    const battleId = uuidv4();
    const newBattle = {
      battleId,
      boss: randomBoss,
      damageRecords: [],
      startTime: new Date(),
      endTime: null,
      isActive: true,
    };
    
    // 保存到数据库
    await bossesCollection.insertOne(newBattle);
    
    currentBossBattle = newBattle;
    
    console.log(`🐉 新的世界BOSS已生成: ${randomBoss.name} (${battleId})`);
    
    return newBattle;
  } catch (error) {
    console.error('❌ 生成世界BOSS失败:', error);
    throw error;
  }
}

/**
 * 获取当前BOSS战斗状态
 */
async function getCurrentBoss(req, res) {
  try {
    if (!currentBossBattle) {
      return res.json({
        success: true,
        battle: null,
      });
    }
    
    res.json({
      success: true,
      battle: currentBossBattle,
    });
  } catch (error) {
    console.error('❌ 获取BOSS状态失败:', error);
    res.status(500).json({
      success: false,
      error: '获取BOSS状态失败',
      message: error.message,
    });
  }
}

/**
 * 玩家攻击BOSS
 */
async function attackBoss(playerId, playerName, level, damage) {
  try {
    if (!currentBossBattle || !currentBossBattle.isActive) {
      return { success: false, error: '当前没有活跃的BOSS' };
    }
    
    const bossesCollection = getCollection('world_bosses');
    
    // 扣除BOSS血量
    const newHealth = Math.max(0, currentBossBattle.boss.currentHealth - damage);
    currentBossBattle.boss.currentHealth = newHealth;
    
    // 更新或添加玩家伤害记录
    let playerRecord = currentBossBattle.damageRecords.find(r => r.playerId === playerId);
    
    if (playerRecord) {
      playerRecord.totalDamage += damage;
      playerRecord.hitCount += 1;
      playerRecord.lastHitTime = new Date();
    } else {
      playerRecord = {
        playerId,
        playerName,
        level,
        totalDamage: damage,
        hitCount: 1,
        lastHitTime: new Date(),
      };
      currentBossBattle.damageRecords.push(playerRecord);
    }
    
    // 保存到数据库
    await bossesCollection.updateOne(
      { battleId: currentBossBattle.battleId },
      {
        $set: {
          'boss.currentHealth': newHealth,
          damageRecords: currentBossBattle.damageRecords,
        },
      }
    );
    
    // 检查BOSS是否被击败
    if (newHealth <= 0) {
      await defeatBoss();
      return {
        success: true,
        bossDefeated: true,
        battle: currentBossBattle,
      };
    }
    
    return {
      success: true,
      bossDefeated: false,
      battle: currentBossBattle,
    };
  } catch (error) {
    console.error('❌ 攻击BOSS失败:', error);
    return { success: false, error: '攻击失败' };
  }
}

/**
 * BOSS被击败
 */
async function defeatBoss() {
  try {
    if (!currentBossBattle) return;
    
    const bossesCollection = getCollection('world_bosses');
    
    // 标记战斗结束
    currentBossBattle.isActive = false;
    currentBossBattle.endTime = new Date();
    
    // 计算奖励
    const rewards = calculateRewards(currentBossBattle);
    
    // 保存到数据库
    await bossesCollection.updateOne(
      { battleId: currentBossBattle.battleId },
      {
        $set: {
          isActive: false,
          endTime: currentBossBattle.endTime,
          rewards,
        },
      }
    );
    
    console.log(`🎉 世界BOSS被击败: ${currentBossBattle.boss.name}`);
    console.log(`📊 参与人数: ${currentBossBattle.damageRecords.length}`);
    console.log(`💰 总伤害: ${currentBossBattle.damageRecords.reduce((sum, r) => sum + r.totalDamage, 0)}`);
    
    // 延迟生成新BOSS（30秒后）
    setTimeout(async () => {
      await spawnNewBoss();
      console.log('🐉 新的世界BOSS已刷新');
    }, 30000);
    
    return rewards;
  } catch (error) {
    console.error('❌ 处理BOSS击败失败:', error);
    throw error;
  }
}

/**
 * 计算奖励
 */
function calculateRewards(battle) {
  const rewards = {};
  const baseRewards = battle.boss.rewards;
  
  // 按伤害排名分配奖励
  const sortedRecords = [...battle.damageRecords].sort((a, b) => b.totalDamage - a.totalDamage);
  
  sortedRecords.forEach((record, index) => {
    const rank = index + 1;
    let multiplier = 1.0;
    
    // 前三名额外奖励
    if (rank === 1) {
      multiplier = 2.0; // 第一名双倍奖励
    } else if (rank === 2) {
      multiplier = 1.5; // 第二名1.5倍奖励
    } else if (rank === 3) {
      multiplier = 1.3; // 第三名1.3倍奖励
    }
    
    // 根据伤害贡献度调整奖励
    const damagePercent = record.totalDamage / battle.boss.maxHealth;
    const contributionBonus = Math.min(damagePercent * 0.5, 0.5); // 最多50%额外奖励
    
    rewards[record.playerId] = {
      playerId: record.playerId,
      playerName: record.playerName,
      rank,
      exp: Math.floor(baseRewards.exp * multiplier * (1 + contributionBonus)),
      spiritStones: Math.floor(baseRewards.spiritStones * multiplier * (1 + contributionBonus)),
      items: generateRandomItems(baseRewards.items, rank),
    };
  });
  
  return rewards;
}

/**
 * 生成随机物品
 */
function generateRandomItems(baseCount, rank) {
  const items = [];
  const itemPool = [
    '神龙之鳞',
    '魔界精华',
    '凤凰羽毛',
    '远古符文',
    '传说装备碎片',
    '高级经验丹',
    '灵石袋',
  ];
  
  // 根据排名增加物品数量
  let count = baseCount;
  if (rank === 1) count += 3;
  else if (rank === 2) count += 2;
  else if (rank === 3) count += 1;
  
  for (let i = 0; i < count; i++) {
    const randomItem = itemPool[Math.floor(Math.random() * itemPool.length)];
    items.push(randomItem);
  }
  
  return items;
}

/**
 * 获取BOSS战斗历史
 */
async function getBossHistory(req, res) {
  try {
    const { page = 1, limit = 10 } = req.query;
    const bossesCollection = getCollection('world_bosses');
    
    const skip = (parseInt(page) - 1) * parseInt(limit);
    const history = await bossesCollection
      .find({ isActive: false })
      .sort({ endTime: -1 })
      .skip(skip)
      .limit(parseInt(limit))
      .toArray();
    
    const total = await bossesCollection.countDocuments({ isActive: false });
    
    res.json({
      success: true,
      history,
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        totalPages: Math.ceil(total / parseInt(limit)),
      },
    });
  } catch (error) {
    console.error('❌ 获取BOSS历史失败:', error);
    res.status(500).json({
      success: false,
      error: '获取历史失败',
      message: error.message,
    });
  }
}

module.exports = {
  initializeWorldBoss,
  spawnNewBoss,
  getCurrentBoss,
  attackBoss,
  defeatBoss,
  getBossHistory,
  getCurrentBossBattle: () => currentBossBattle,
};
