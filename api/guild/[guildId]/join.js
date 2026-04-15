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

    const player = await playersCollection.findOne({ playerId });
    if (!player) {
      return sendJson(res, 404, {
        success: false,
        error: '玩家不存在',
      });
    }

    if (player.guildId) {
      return sendJson(res, 400, {
        success: false,
        error: '你已经加入了工会',
      });
    }

    if ((guild.members || []).length >= (guild.maxMembers || 20)) {
      return sendJson(res, 400, {
        success: false,
        error: '工会人数已满',
      });
    }

    const now = new Date();

    await guildsCollection.updateOne(
      { guildId },
      {
        $push: {
          members: {
            playerId,
            name: player.name,
            role: 'member',
            contribution: 0,
            joinedAt: now,
            joinTime: now,
            lastActiveTime: now,
          },
        },
        $set: {
          updatedAt: now,
        },
        $inc: {
          'stats.memberCount': 1,
          'stats.totalPower': player.power || 0,
        },
      }
    );

    await playersCollection.updateOne({ playerId }, { $set: { guildId } });

    return sendJson(res, 200, {
      success: true,
      message: '加入工会成功',
      guildId,
    });
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '加入工会失败',
      message: error.message,
    });
  }
};
