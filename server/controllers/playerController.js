const { getCollection } = require('../config/database');
const { v4: uuidv4 } = require('uuid');

/**
 * 注册/登录玩家
 */
async function registerPlayer(req, res) {
  try {
    const { name, deviceId } = req.body;

    if (!name || !deviceId) {
      return res.status(400).json({
        success: false,
        error: '缺少必要参数: name 和 deviceId',
      });
    }

    const playersCollection = getCollection('players');

    // 检查设备是否已注册
    let player = await playersCollection.findOne({ deviceId });

    if (player) {
      // 设备已存在，返回现有玩家信息
      console.log(`✅ 玩家登录: ${player.name} (${player.playerId})`);
      
      // 更新最后登录时间
      await playersCollection.updateOne(
        { deviceId },
        { 
          $set: { 
            lastLoginAt: new Date(),
          } 
        }
      );

      return res.json({
        success: true,
        message: '登录成功',
        player: {
          playerId: player.playerId,
          name: player.name,
          level: player.level || 1,
          power: player.power || 0,
          guildId: player.guildId || null,
        },
      });
    }

    // 新设备，创建新玩家
    const playerId = uuidv4();
    const newPlayer = {
      playerId,
      name,
      deviceId,
      level: 1,
      power: 0,
      guildId: null,
      createdAt: new Date(),
      lastLoginAt: new Date(),
    };

    await playersCollection.insertOne(newPlayer);
    console.log(`🆕 新玩家注册: ${name} (${playerId})`);

    res.json({
      success: true,
      message: '注册成功',
      player: {
        playerId: newPlayer.playerId,
        name: newPlayer.name,
        power: newPlayer.power,
        guildId: newPlayer.guildId,
      },
    });
  } catch (error) {
    console.error('❌ 注册玩家失败:', error);
    res.status(500).json({
      success: false,
      error: '注册失败',
      message: error.message,
    });
  }
}

/**
 * 获取玩家信息
 */
async function getPlayerInfo(req, res) {
  try {
    const { playerId } = req.params;

    const playersCollection = getCollection('players');
    const player = await playersCollection.findOne({ playerId });

    if (!player) {
      return res.status(404).json({
        success: false,
        error: '玩家不存在',
      });
    }

    // 返回完整的玩家数据，包括经验、灵石、装备、道具等
    const playerData = {
      playerId: player.playerId,
      name: player.name,
      level: player.level || 1,
      currentLayer: player.currentLayer || 1,  // 返回当前层数
      power: player.power || 0,
      guildId: player.guildId || null,
      createdAt: player.createdAt,
      lastLoginAt: player.lastLoginAt,
      // 添加完整的游戏数据
      currentExp: player.currentExp || 0,
      totalExp: player.totalExp || 100,
      spiritStones: player.spiritStones || 0,
      currentHealth: player.currentHealth || null,
      currentMana: player.currentMana || null,
      cultivationPoints: player.cultivationPoints || 0,
      equipment: player.equipment || [],
      equipped: player.equipped || [],
      items: player.items || {},
      materials: player.materials || {},  // 材料背包
      learnedTechniques: player.learnedTechniques || [],
    };

    console.log(`✅ 获取玩家完整信息: ${player.name} (${playerId})`);
    console.log(`   - 境界: 等级${playerData.level}第${player.currentLayer || 1}层, 经验: ${playerData.currentExp}/${playerData.totalExp}`);
    console.log(`   - 灵石: ${playerData.spiritStones}, 装备: ${playerData.equipment.length}件`);
    console.log(`   - 道具种类: ${Object.keys(playerData.items).length}`);
    console.log(`   - 材料种类: ${Object.keys(playerData.materials).length}`);
    console.log(`   - 功法数量: ${playerData.learnedTechniques.length}`);

    res.json({
      success: true,
      player: playerData,
    });
  } catch (error) {
    console.error('❌ 获取玩家信息失败:', error);
    res.status(500).json({
      success: false,
      error: '获取玩家信息失败',
      message: error.message,
    });
  }
}

/**
 * 更新玩家信息
 */
async function updatePlayerInfo(req, res) {
  try {
    const { playerId } = req.params;
    const updateData = req.body;

    // 移除不允许更新的字段
    delete updateData.playerId;
    delete updateData.deviceId;
    delete updateData.createdAt;

    const playersCollection = getCollection('players');
    const result = await playersCollection.updateOne(
      { playerId },
      { $set: { ...updateData, updatedAt: new Date() } }
    );

    if (result.matchedCount === 0) {
      return res.status(404).json({
        success: false,
        error: '玩家不存在',
      });
    }

    console.log(`📝 玩家信息已更新: ${playerId}`);

    res.json({
      success: true,
      message: '更新成功',
    });
  } catch (error) {
    console.error('❌ 更新玩家信息失败:', error);
    res.status(500).json({
      success: false,
      error: '更新失败',
      message: error.message,
    });
  }
}

/**
 * 批量更新玩家数据
 */
async function batchUpdatePlayer(req, res) {
  try {
    const { playerId } = req.params;
    const updates = req.body;

    console.log('📦 批量更新玩家数据:');
    console.log('  - 玩家ID:', playerId);
    console.log('  - 更新字段:', Object.keys(updates).join(', '));

    const playersCollection = getCollection('players');

    // 添加更新时间
    updates.updatedAt = new Date();

    const result = await playersCollection.updateOne(
      { playerId },
      { $set: updates },
      { upsert: true }
    );

    console.log('✅ 批量更新结果:');
    console.log('  - 修改数量:', result.modifiedCount);
    console.log('  - 插入数量:', result.upsertedCount);

    res.json({
      success: true,
      message: '批量更新成功',
      data: {
        playerId,
        modified: result.modifiedCount,
        upserted: result.upsertedCount,
      },
    });
  } catch (error) {
    console.error('❌ 批量更新失败:', error);
    res.status(500).json({
      success: false,
      error: '批量更新失败',
      message: error.message,
    });
  }
}

module.exports = {
  registerPlayer,
  getPlayerInfo,
  updatePlayerInfo,
  batchUpdatePlayer,
};
