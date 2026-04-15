const bcrypt = require('bcryptjs');
const { getCollection } = require('../_lib/db');
const { sendJson, methodNotAllowed } = require('../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { username, password } = req.body || {};

    if (!username || !password) {
      return sendJson(res, 400, {
        success: false,
        error: '缺少必要参数: username, password',
      });
    }

    const accountsCollection = await getCollection('accounts');
    const playersCollection = await getCollection('players');

    const account = await accountsCollection.findOne({ username });
    if (!account) {
      return sendJson(res, 401, {
        success: false,
        error: '用户名或密码错误',
      });
    }

    const isPasswordValid = await bcrypt.compare(password, account.password);
    if (!isPasswordValid) {
      return sendJson(res, 401, {
        success: false,
        error: '用户名或密码错误',
      });
    }

    const player = await playersCollection.findOne({ playerId: account.playerId });
    if (!player) {
      return sendJson(res, 404, {
        success: false,
        error: '玩家数据不存在',
      });
    }

    await accountsCollection.updateOne(
      { accountId: account.accountId },
      { $set: { lastLoginAt: new Date() } }
    );

    await playersCollection.updateOne(
      { playerId: player.playerId },
      { $set: { lastLoginAt: new Date() } }
    );

    return sendJson(res, 200, {
      success: true,
      message: '登录成功',
      account: {
        accountId: account.accountId,
        username: account.username,
      },
      player: {
        playerId: player.playerId,
        name: player.name,
        level: player.level,
        power: player.power,
        guildId: player.guildId,
      },
    });
  } catch (error) {
    return sendJson(res, 500, {
      success: false,
      error: '登录失败',
      message: error.message,
    });
  }
};
