const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { guildId } = req.query || {};
    const { leaderId, targetPlayerId } = req.body || {};

    if (!guildId || !leaderId || !targetPlayerId) {
      return sendJson(res, 400, { success: false, error: '缺少必要参数' });
    }

    const guildsCollection = await getCollection('guilds');
    const playersCollection = await getCollection('players');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

    const leaderMember = (guild.members || []).find((m) => m.playerId === leaderId);
    if (!leaderMember || (leaderMember.role !== 'leader' && leaderMember.role !== 'elder')) {
      return sendJson(res, 403, { success: false, error: '没有权限' });
    }

    const targetPlayer = await playersCollection.findOne({ playerId: targetPlayerId });
    if (!targetPlayer) return sendJson(res, 404, { success: false, error: '目标玩家不存在' });

    await guildsCollection.updateOne(
      { guildId },
      {
        $pull: { members: { playerId: targetPlayerId } },
        $inc: { 'stats.memberCount': -1, 'stats.totalPower': -(targetPlayer.power || 0) },
        $set: { updatedAt: new Date() },
      }
    );

    await playersCollection.updateOne({ playerId: targetPlayerId }, { $set: { guildId: null } });

    return sendJson(res, 200, { success: true, message: '踢出成功' });
  } catch (error) {
    return sendJson(res, 500, { success: false, error: '踢出失败', message: error.message });
  }
};
