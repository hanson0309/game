const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { playerId } = req.query || {};

    if (!playerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: playerId' });
    }

    const achievementsCollection = await getCollection('player_achievements');
    const playerAchievements = await achievementsCollection.findOne({ playerId });

    if (!playerAchievements) {
      return sendJson(res, 200, { success: true, data: { newlyCompleted: [] } });
    }

    return sendJson(res, 200, { success: true, data: { newlyCompleted: [] } });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '检查成就失败', message: error.message });
  }
};
