const { getCollection } = require('../../_lib/db');
const { sendJson, methodNotAllowed } = require('../../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'GET') return methodNotAllowed(res);

  try {
    const { guildId } = req.query || {};

    if (!guildId) {
      return sendJson(res, 400, {
        success: false,
        error: '缺少必要参数: guildId',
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

    const memberIds = (guild.members || []).map((m) => m.playerId);
    const members = await playersCollection
      .find({ playerId: { $in: memberIds } })
      .project({ password: 0 })
      .toArray();

    const membersMap = new Map(members.map((m) => [m.playerId, m]));

    const guildWithMembers = {
      ...guild,
      members: (guild.members || []).map((m) => {
        const p = membersMap.get(m.playerId);
        return {
          ...m,
          level: p?.level || 1,
          power: p?.power || 0,
          lastLoginAt: p?.lastLoginAt,
        };
      }),
    };

    return sendJson(res, 200, {
      success: true,
      guild: guildWithMembers,
    });
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '获取工会信息失败',
      message: error.message,
    });
  }
};
