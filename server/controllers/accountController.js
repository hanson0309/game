const { getCollection } = require('../config/database');
const { v4: uuidv4 } = require('uuid');
const bcrypt = require('bcryptjs');

/**
 * 账号注册
 */
async function register(req, res) {
  try {
    const { username, password, playerName } = req.body;

    if (!username || !password || !playerName) {
      return res.status(400).json({
        success: false,
        error: '缺少必要参数: username, password, playerName',
      });
    }

    // 验证用户名格式（4-20个字符，字母数字下划线）
    if (!/^[a-zA-Z0-9_]{4,20}$/.test(username)) {
      return res.status(400).json({
        success: false,
        error: '用户名格式不正确（4-20个字符，仅限字母数字下划线）',
      });
    }

    // 验证密码长度
    if (password.length < 6 || password.length > 50) {
      return res.status(400).json({
        success: false,
        error: '密码长度必须在6-50个字符之间',
      });
    }

    const accountsCollection = getCollection('accounts');
    const playersCollection = getCollection('players');

    // 检查用户名是否已存在
    const existingAccount = await accountsCollection.findOne({ username });
    if (existingAccount) {
      return res.status(409).json({
        success: false,
        error: '用户名已存在',
      });
    }

    // 加密密码
    const hashedPassword = await bcrypt.hash(password, 10);

    // 创建账号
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

    // 创建玩家数据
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

    console.log(`🆕 新账号注册: ${username} -> ${playerName} (${playerId})`);

    res.json({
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
    console.error('❌ 注册失败:', error);
    res.status(500).json({
      success: false,
      error: '注册失败',
      message: error.message,
    });
  }
}

/**
 * 账号登录
 */
async function login(req, res) {
  try {
    const { username, password } = req.body;

    if (!username || !password) {
      return res.status(400).json({
        success: false,
        error: '缺少必要参数: username, password',
      });
    }

    const accountsCollection = getCollection('accounts');
    const playersCollection = getCollection('players');

    // 查找账号
    const account = await accountsCollection.findOne({ username });
    if (!account) {
      return res.status(401).json({
        success: false,
        error: '用户名或密码错误',
      });
    }

    // 验证密码
    const isPasswordValid = await bcrypt.compare(password, account.password);
    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        error: '用户名或密码错误',
      });
    }

    // 获取玩家数据
    const player = await playersCollection.findOne({ playerId: account.playerId });
    if (!player) {
      return res.status(404).json({
        success: false,
        error: '玩家数据不存在',
      });
    }

    // 更新最后登录时间
    await accountsCollection.updateOne(
      { accountId: account.accountId },
      { $set: { lastLoginAt: new Date() } }
    );
    await playersCollection.updateOne(
      { playerId: player.playerId },
      { $set: { lastLoginAt: new Date() } }
    );

    console.log(`✅ 账号登录: ${username} -> ${player.name} (${player.playerId})`);

    res.json({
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
    console.error('❌ 登录失败:', error);
    res.status(500).json({
      success: false,
      error: '登录失败',
      message: error.message,
    });
  }
}

/**
 * 修改密码
 */
async function changePassword(req, res) {
  try {
    const { username, oldPassword, newPassword } = req.body;

    if (!username || !oldPassword || !newPassword) {
      return res.status(400).json({
        success: false,
        error: '缺少必要参数',
      });
    }

    if (newPassword.length < 6 || newPassword.length > 50) {
      return res.status(400).json({
        success: false,
        error: '新密码长度必须在6-50个字符之间',
      });
    }

    const accountsCollection = getCollection('accounts');

    // 查找账号
    const account = await accountsCollection.findOne({ username });
    if (!account) {
      return res.status(404).json({
        success: false,
        error: '账号不存在',
      });
    }

    // 验证旧密码
    const isPasswordValid = await bcrypt.compare(oldPassword, account.password);
    if (!isPasswordValid) {
      return res.status(401).json({
        success: false,
        error: '旧密码错误',
      });
    }

    // 加密新密码
    const hashedPassword = await bcrypt.hash(newPassword, 10);

    // 更新密码
    await accountsCollection.updateOne(
      { accountId: account.accountId },
      { $set: { password: hashedPassword } }
    );

    console.log(`🔐 密码修改成功: ${username}`);

    res.json({
      success: true,
      message: '密码修改成功',
    });
  } catch (error) {
    console.error('❌ 修改密码失败:', error);
    res.status(500).json({
      success: false,
      error: '修改密码失败',
      message: error.message,
    });
  }
}

module.exports = {
  register,
  login,
  changePassword,
};
