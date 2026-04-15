const { v4: uuidv4 } = require('uuid');
const { getCollection } = require('../_lib/db');
const { sendJson, methodNotAllowed } = require('../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { name, deviceId } = req.body || {};

    if (!name || !deviceId) {
      return sendJson(res, 400, {
        success: false,
        error: '缺少必要参数: name 和 deviceId',
      });
    }

    const playersCollection = await getCollection('players');
    const player = await playersCollection.findOne({ deviceId });

    if (player) {
      await playersCollection.updateOne(
        { deviceId },
        { $set: { lastLoginAt: new Date() } }
      );

      return sendJson(res, 200, {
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

    return sendJson(res, 200, {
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
    return sendJson(res, 500, {
      success: false,
      error: '注册失败',
      message: error.message,
    });
  }
};
