const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { guildId } = req.query || {};
    const { playerId } = req.body || {};

    if (!guildId || !playerId) {
      return sendJson(res, 400, {
        success: false,
        error: '缺少必要参数',
      });
    }

    const guildsCollection = await getCollection('guilds');
    const playersCollection = await getCollection('players');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return sendJson(res, 404, {
        success: false,
        error: '工会不存在',
      });
    }

    const member = (guild.members || []).find((m) => m.playerId === playerId);
    if (!member) {
      return sendJson(res, 400, {
        success: false,
        error: '你不在该工会中',
      });
    }

    if (guild.leaderId === playerId) {
      return sendJson(res, 400, {
        success: false,
        error: '会长不能直接退出工会',
      });
    }

    const player = await playersCollection.findOne({ playerId });

    await guildsCollection.updateOne(
      { guildId },
      {
        $pull: { members: { playerId } },
        $set: { updatedAt: new Date() },
        $inc: {
          'stats.memberCount': -1,
          'stats.totalPower': -(player?.power || 0),
        },
      }
    );

    await playersCollection.updateOne({ playerId }, { $set: { guildId: null } });

    return sendJson(res, 200, {
      success: true,
      message: '退出工会成功',
    });
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '退出工会失败',
      message: error.message,
    });
  }
};
