const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { playerId } = req.query || {};
    const { achievementId } = req.body || {};

    if (!playerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数: playerId' });
    }

    const achievementsCollection = await getCollection('player_achievements');
    const playerAchievements = await achievementsCollection.findOne({ playerId });

    if (!playerAchievements) {
      return sendJson(res, 404, { success: false, error: '未找到玩家成就数据' });
    }

    const achievementIndex = (playerAchievements.achievements || []).findIndex(
      (a) => a.id === achievementId
    );
    if (achievementIndex === -1) {
      return sendJson(res, 404, { success: false, error: '未找到该成就' });
    }

    playerAchievements.achievements[achievementIndex].claimed = true;
    playerAchievements.achievements[achievementIndex].claimedAt = new Date().toISOString();

    await achievementsCollection.updateOne(
      { playerId },
      { $set: { achievements: playerAchievements.achievements, lastUpdated: new Date().toISOString() } }
    );

    return sendJson(res, 200, {
      success: true,
      message: '成就奖励已领取',
      data: { achievementId, claimed: true },
    });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '领取成就奖励失败', message: error.message });
  }
};
