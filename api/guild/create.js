const { v4: uuidv4 } = require('uuid');
const { getCollection } = require('../_lib/db');
const { sendJson, methodNotAllowed } = require('../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { name, leaderId } = req.body || {};

    if (!name || !leaderId) {
      return sendJson(res, 400, {
        success: false,
        error: '缺少必要参数: name 和 leaderId',
      });
    }

    const guildsCollection = await getCollection('guilds');
    const playersCollection = await getCollection('players');

    const player = await playersCollection.findOne({ playerId: leaderId });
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

    const existingGuild = await guildsCollection.findOne({ name });
    if (existingGuild) {
      return sendJson(res, 400, {
        success: false,
        error: '工会名已存在',
      });
    }

    const guildId = uuidv4();
    const now = new Date();
    const newGuild = {
      guildId,
      name,
      leaderId,
      level: 1,
      exp: 0,
      members: [
        {
          playerId: leaderId,
          name: player.name,
          role: 'leader',
          contribution: 0,
          joinedAt: now,
          joinTime: now,
          lastActiveTime: now,
        },
      ],
      maxMembers: 20,
      announcement: '欢迎加入本工会！',
      treasury: {
        spiritStones: 0,
        items: [],
      },
      stats: {
        totalPower: player.power || 0,
        memberCount: 1,
        weeklyActivity: 0,
      },
      createdAt: now,
      updatedAt: now,
    };

    await guildsCollection.insertOne(newGuild);
    await playersCollection.updateOne({ playerId: leaderId }, { $set: { guildId } });

    return sendJson(res, 200, {
      success: true,
      message: '工会创建成功',
      guild: newGuild,
    });
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '创建工会失败',
      message: error.message,
    });
  }
};
