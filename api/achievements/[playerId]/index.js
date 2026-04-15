const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  try {
    const { playerId } = req.query || {};

    if (!playerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: playerId' });
    }

    const achievementsCollection = await getCollection('player_achievements');

    if (req.method === 'GET') {
      const playerAchievements = await achievementsCollection.findOne({ playerId });

      if (!playerAchievements) {
        return sendJson(res, 200, {
          success: true,
          data: { playerId, achievements: [], lastUpdated: new Date().toISOString() },
        });
      }

      return sendJson(res, 200, { success: true, data: playerAchievements });
    }

    if (req.method === 'POST') {
      const { achievements } = req.body || {};

      const result = await achievementsCollection.updateOne(
        { playerId },
        { $set: { achievements, lastUpdated: new Date().toISOString() } },
        { upsert: true }
      );

      return sendJson(res, 200, {
        success: true,
        message: '成就进度已更新',
        data: { playerId, modified: result.modifiedCount, upserted: result.upsertedCount },
      });
    }

    return methodNotAllowed(res);
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '成就操作失败', message: error.message });
  }
};
