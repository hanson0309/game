const { getCollection } = require('../_lib/db');
const { sendJson, methodNotAllowed } = require('../_lib/response');

module.exports = async (req, res) => {
  try {
    const { playerId } = req.query || {};

    if (!playerId) {
      return sendJson(res, 400, {
        success: false,
        error: '缺少必要参数: playerId',
      });
    }

    const playersCollection = await getCollection('players');

    if (req.method === 'GET') {
      const player = await playersCollection.findOne({ playerId });

      if (!player) {
        return sendJson(res, 404, {
          success: false,
          error: '玩家不存在',
        });
      }

      const playerData = {
        playerId: player.playerId,
        name: player.name,
        level: player.level || 1,
        currentLayer: player.currentLayer || 1,
        power: player.power || 0,
        guildId: player.guildId || null,
        createdAt: player.createdAt,
        lastLoginAt: player.lastLoginAt,
        currentExp: player.currentExp || 0,
        totalExp: player.totalExp || 100,
        spiritStones: player.spiritStones || 0,
        currentHealth: player.currentHealth || null,
        currentMana: player.currentMana || null,
        cultivationPoints: player.cultivationPoints || 0,
        equipment: player.equipment || [],
        equipped: player.equipped || [],
        items: player.items || {},
        learnedTechniques: player.learnedTechniques || [],
      };

      return sendJson(res, 200, {
        success: true,
        player: playerData,
      });
    }

    if (req.method === 'PUT') {
      const updateData = req.body || {};

      delete updateData.playerId;
      delete updateData.deviceId;
      delete updateData.createdAt;

      const result = await playersCollection.updateOne(
        { playerId },
        { $set: { ...updateData, updatedAt: new Date() } }
      );

      if (result.matchedCount === 0) {
        return sendJson(res, 404, {
          success: false,
          error: '玩家不存在',
        });
      }

      return sendJson(res, 200, {
        success: true,
        message: '更新成功',
      });
    }

    return methodNotAllowed(res);
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '获取玩家信息失败',
      message: error.message,
    });
  }
};
