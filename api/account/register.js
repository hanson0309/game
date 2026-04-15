const bcrypt = require('bcryptjs');
const { v4: uuidv4 } = require('uuid');
const { getCollection } = require('../_lib/db');
const { sendJson, methodNotAllowed } = require('../_lib/response');

module.exports = async (req, res) => {
  if (req.method !== 'POST') return methodNotAllowed(res);

  try {
    const { username, password, playerName } = req.body || {};

    if (!username || !password || !playerName) {
      return sendJson(res, 400, {
        success: false,
        error: '缺少必要参数: username, password, playerName',
      });
    }

    if (!/^[a-zA-Z0-9_]{4,20}$/.test(username)) {
      return sendJson(res, 400, {
        success: false,
        error: '用户名格式不正确（4-20个字符，仅限字母数字下划线）',
      });
    }

    if (password.length < 6 || password.length > 50) {
      return sendJson(res, 400, {
        success: false,
        error: '密码长度必须在6-50个字符之间',
      });
    }

    const accountsCollection = await getCollection('accounts');
    const playersCollection = await getCollection('players');

    const existingAccount = await accountsCollection.findOne({ username });
    if (existingAccount) {
      return sendJson(res, 409, {
        success: false,
        error: '用户名已存在',
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const accountId = uuidv4();
    const playerId = uuidv4();

    const account = {
      accountId,
      username,
      password: hashedPassword,
      playerId,
      createdAt: new Date(),
      lastLoginAt: new Date(),
    };

    const player = {
      playerId,
      accountId,
      name: playerName,
      level: 1,
      power: 0,
      guildId: null,
      createdAt: new Date(),
      lastLoginAt: new Date(),
    };

    await accountsCollection.insertOne(account);
    await playersCollection.insertOne(player);

    return sendJson(res, 200, {
      success: true,
      message: '注册成功',
      account: {
        accountId,
        username,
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
      error: '注册失败',
      message: error.message,
    });
  }
};
