/**
 * 统一 API 路由处理器 - 合并所有端点到单个函数
 * 解决 Vercel Hobby 套餐 12 函数限制
 */

const { MongoClient } = require('mongodb');
const { v4: uuidv4 } = require('uuid');
const bcrypt = require('bcryptjs');

// MongoDB 连接缓存（Serverless 优化）
let cachedClient = null;
let cachedDb = null;

async function getDb() {
  if (cachedDb) return cachedDb;

  const uri = process.env.MONGODB_URI;
  if (!uri) {
    throw new Error('Missing MONGODB_URI environment variable');
  }

  if (!cachedClient) {
    cachedClient = new MongoClient(uri, {
      maxPoolSize: 10,
      minPoolSize: 0,
      serverSelectionTimeoutMS: 10000,
      socketTimeoutMS: 45000,
    });
    await cachedClient.connect();
  }

  cachedDb = cachedClient.db('xiuxian_game');
  return cachedDb;
}

async function getCollection(name) {
  const db = await getDb();
  return db.collection(name);
}

// 响应辅助函数
function sendJson(res, status, body) {
  res.statusCode = status;
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.end(JSON.stringify(body));
}

// ==================== 账号相关 ====================

async function accountRegister(req, res) {
  const { username, password, playerName } = req.body || {};

  if (!username || !password || !playerName) {
    return sendJson(res, 400, { success: false, error: '缺少必要参数' });
  }

  if (!/^[a-zA-Z0-9_]{4,20}$/.test(username)) {
    return sendJson(res, 400, { success: false, error: '用户名格式不正确' });
  }

  if (password.length < 6 || password.length > 50) {
    return sendJson(res, 400, { success: false, error: '密码长度必须在6-50个字符之间' });
  }

  const accountsCollection = await getCollection('accounts');
  const playersCollection = await getCollection('players');

  const existingAccount = await accountsCollection.findOne({ username });
  if (existingAccount) {
    return sendJson(res, 409, { success: false, error: '用户名已存在' });
  }

  const hashedPassword = await bcrypt.hash(password, 10);
  const accountId = uuidv4();
  const playerId = uuidv4();

  const account = {
    accountId, username, password: hashedPassword, playerId,
    createdAt: new Date(), lastLoginAt: new Date(),
  };

  const player = {
    playerId, accountId, name: playerName, level: 1, power: 0, guildId: null,
    createdAt: new Date(), lastLoginAt: new Date(),
  };

  await accountsCollection.insertOne(account);
  await playersCollection.insertOne(player);

  return sendJson(res, 200, {
    success: true, message: '注册成功',
    account: { accountId, username },
    player: { playerId: player.playerId, name: player.name, level: player.level, power: player.power, guildId: player.guildId },
  });
}

async function accountLogin(req, res) {
  const { username, password } = req.body || {};

  if (!username || !password) {
    return sendJson(res, 400, { success: false, error: '缺少必要参数' });
  }

  const accountsCollection = await getCollection('accounts');
  const playersCollection = await getCollection('players');

  const account = await accountsCollection.findOne({ username });
  if (!account) {
    return sendJson(res, 401, { success: false, error: '用户名或密码错误' });
  }

  const isPasswordValid = await bcrypt.compare(password, account.password);
  if (!isPasswordValid) {
    return sendJson(res, 401, { success: false, error: '用户名或密码错误' });
  }

  const player = await playersCollection.findOne({ playerId: account.playerId });
  if (!player) {
    return sendJson(res, 404, { success: false, error: '玩家数据不存在' });
  }

  await accountsCollection.updateOne({ accountId: account.accountId }, { $set: { lastLoginAt: new Date() } });
  await playersCollection.updateOne({ playerId: player.playerId }, { $set: { lastLoginAt: new Date() } });

  return sendJson(res, 200, {
    success: true, message: '登录成功',
    account: { accountId: account.accountId, username: account.username },
    player: {
      playerId: player.playerId,
      name: player.name,
      level: player.level || 1,
      currentLayer: player.currentLayer || 1,
      power: player.power || 0,
      guildId: player.guildId || null,
      currentExp: player.currentExp || 0,
      totalExp: player.totalExp || 100,
      spiritStones: player.spiritStones || 0,
      currentHealth: player.currentHealth || null,
      currentMana: player.currentMana || null,
      cultivationPoints: player.cultivationPoints || 0,
      equipment: player.equipment || [],
      equipped: player.equipped || [],
      items: player.items || {},
      materials: player.materials || {},  // 材料背包
      learnedTechniques: player.learnedTechniques || [],
    },
  });
}

async function accountChangePassword(req, res) {
  const { username, oldPassword, newPassword } = req.body || {};

  if (!username || !oldPassword || !newPassword) {
    return sendJson(res, 400, { success: false, error: '缺少必要参数' });
  }

  if (newPassword.length < 6 || newPassword.length > 50) {
    return sendJson(res, 400, { success: false, error: '新密码长度必须在6-50个字符之间' });
  }

  const accountsCollection = await getCollection('accounts');
  const account = await accountsCollection.findOne({ username });

  if (!account) {
    return sendJson(res, 404, { success: false, error: '账号不存在' });
  }

  const isPasswordValid = await bcrypt.compare(oldPassword, account.password);
  if (!isPasswordValid) {
    return sendJson(res, 401, { success: false, error: '旧密码错误' });
  }

  const hashedPassword = await bcrypt.hash(newPassword, 10);
  await accountsCollection.updateOne({ accountId: account.accountId }, { $set: { password: hashedPassword } });

  return sendJson(res, 200, { success: true, message: '密码修改成功' });
}

// ==================== 玩家相关 ====================

async function playerRegister(req, res) {
  const { name, deviceId } = req.body || {};

  if (!name || !deviceId) {
    return sendJson(res, 400, { success: false, error: '缺少必要参数' });
  }

  const playersCollection = await getCollection('players');
  const player = await playersCollection.findOne({ deviceId });

  if (player) {
    await playersCollection.updateOne({ deviceId }, { $set: { lastLoginAt: new Date() } });
    return sendJson(res, 200, {
      success: true, message: '登录成功',
      player: { playerId: player.playerId, name: player.name, level: player.level || 1, power: player.power || 0, guildId: player.guildId || null },
    });
  }

  const playerId = uuidv4();
  const newPlayer = {
    playerId, name, deviceId, level: 1, power: 0, guildId: null,
    createdAt: new Date(), lastLoginAt: new Date(),
  };

  await playersCollection.insertOne(newPlayer);

  return sendJson(res, 200, {
    success: true, message: '注册成功',
    player: { playerId: newPlayer.playerId, name: newPlayer.name, power: newPlayer.power, guildId: newPlayer.guildId },
  });
}

async function playerGetInfo(req, res, playerId) {
  const playersCollection = await getCollection('players');
  const player = await playersCollection.findOne({ playerId });

  if (!player) {
    return sendJson(res, 404, { success: false, error: '玩家不存在' });
  }

  const playerData = {
    playerId: player.playerId, name: player.name, level: player.level || 1, currentLayer: player.currentLayer || 1,
    power: player.power || 0, guildId: player.guildId || null, createdAt: player.createdAt, lastLoginAt: player.lastLoginAt,
    currentExp: player.currentExp || 0, totalExp: player.totalExp || 100, spiritStones: player.spiritStones || 0,
    currentHealth: player.currentHealth || null, currentMana: player.currentMana || null, cultivationPoints: player.cultivationPoints || 0,
    equipment: player.equipment || [], equipped: player.equipped || [], items: player.items || {}, materials: player.materials || {}, learnedTechniques: player.learnedTechniques || [],
  };

  return sendJson(res, 200, { success: true, player: playerData });
}

async function playerUpdateInfo(req, res, playerId) {
  const updateData = req.body || {};
  delete updateData.playerId; delete updateData.deviceId; delete updateData.createdAt;

  const playersCollection = await getCollection('players');
  const result = await playersCollection.updateOne({ playerId }, { $set: { ...updateData, updatedAt: new Date() } });

  if (result.matchedCount === 0) {
    return sendJson(res, 404, { success: false, error: '玩家不存在' });
  }

  return sendJson(res, 200, { success: true, message: '更新成功' });
}

async function playerBatchUpdate(req, res, playerId) {
  const updates = req.body || {};
  updates.updatedAt = new Date();

  const playersCollection = await getCollection('players');
  const result = await playersCollection.updateOne({ playerId }, { $set: updates }, { upsert: true });

  return sendJson(res, 200, {
    success: true, message: '批量更新成功',
    data: { playerId, modified: result.modifiedCount, upserted: result.upsertedCount },
  });
}

// ==================== 工会相关 ====================

async function guildCreate(req, res) {
  const { name, leaderId } = req.body || {};

  if (!name || !leaderId) {
    return sendJson(res, 400, { success: false, error: '缺少必要参数' });
  }

  const guildsCollection = await getCollection('guilds');
  const playersCollection = await getCollection('players');

  const player = await playersCollection.findOne({ playerId: leaderId });
  if (!player) return sendJson(res, 404, { success: false, error: '玩家不存在' });
  if (player.guildId) return sendJson(res, 400, { success: false, error: '你已经加入了工会' });

  const existingGuild = await guildsCollection.findOne({ name });
  if (existingGuild) return sendJson(res, 400, { success: false, error: '工会名已存在' });

  const guildId = uuidv4();
  const now = new Date();
  const newGuild = {
    guildId, name, leaderId, level: 1, exp: 0,
    members: [{ playerId: leaderId, name: player.name, role: 'leader', contribution: 0, joinedAt: now, joinTime: now, lastActiveTime: now }],
    maxMembers: 20, announcement: '欢迎加入本工会！',
    treasury: { spiritStones: 0, items: [] },
    stats: { totalPower: player.power || 0, memberCount: 1, weeklyActivity: 0 },
    createdAt: now, updatedAt: now,
  };

  await guildsCollection.insertOne(newGuild);
  await playersCollection.updateOne({ playerId: leaderId }, { $set: { guildId } });

  return sendJson(res, 200, { success: true, message: '工会创建成功', guild: newGuild });
}

async function guildSearch(req, res) {
  const { keyword, page = 1, limit = 10 } = req.query || {};
  const guildsCollection = await getCollection('guilds');

  let dbQuery = {};
  if (keyword) dbQuery.name = { $regex: keyword, $options: 'i' };

  const skip = (parseInt(page, 10) - 1) * parseInt(limit, 10);
  const guilds = await guildsCollection.find(dbQuery).sort({ 'stats.totalPower': -1 }).skip(skip).limit(parseInt(limit, 10)).toArray();
  const total = await guildsCollection.countDocuments(dbQuery);

  return sendJson(res, 200, {
    success: true, guilds,
    pagination: { page: parseInt(page, 10), limit: parseInt(limit, 10), total, totalPages: Math.ceil(total / parseInt(limit, 10)) },
  });
}

async function guildRanking(req, res) {
  const { type = 'power', limit = 50 } = req.query || {};
  const guildsCollection = await getCollection('guilds');

  let sortField = 'stats.totalPower';
  if (type === 'level') sortField = 'level';
  if (type === 'members') sortField = 'stats.memberCount';

  const guilds = await guildsCollection.find({}).sort({ [sortField]: -1 }).limit(parseInt(limit, 10)).toArray();
  return sendJson(res, 200, { success: true, guilds });
}

async function guildGetInfo(req, res, guildId) {
  const guildsCollection = await getCollection('guilds');
  const playersCollection = await getCollection('players');

  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

  const memberIds = (guild.members || []).map(m => m.playerId);
  const members = await playersCollection.find({ playerId: { $in: memberIds } }).project({ password: 0 }).toArray();
  const membersMap = new Map(members.map(m => [m.playerId, m]));

  const guildWithMembers = {
    ...guild,
    members: (guild.members || []).map(m => {
      const p = membersMap.get(m.playerId);
      return { ...m, level: p?.level || 1, power: p?.power || 0, lastLoginAt: p?.lastLoginAt };
    }),
  };

  return sendJson(res, 200, { success: true, guild: guildWithMembers });
}

async function guildJoin(req, res, guildId) {
  const { playerId } = req.body || {};
  if (!playerId) return sendJson(res, 400, { success: false, error: '缺少必要参数' });

  const guildsCollection = await getCollection('guilds');
  const playersCollection = await getCollection('players');

  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

  const player = await playersCollection.findOne({ playerId });
  if (!player) return sendJson(res, 404, { success: false, error: '玩家不存在' });
  if (player.guildId) return sendJson(res, 400, { success: false, error: '你已经加入了工会' });
  if ((guild.members || []).length >= (guild.maxMembers || 20)) return sendJson(res, 400, { success: false, error: '工会人数已满' });

  const now = new Date();
  await guildsCollection.updateOne({ guildId }, {
    $push: { members: { playerId, name: player.name, role: 'member', contribution: 0, joinedAt: now, joinTime: now, lastActiveTime: now } },
    $set: { updatedAt: now },
    $inc: { 'stats.memberCount': 1, 'stats.totalPower': player.power || 0 },
  });
  await playersCollection.updateOne({ playerId }, { $set: { guildId } });

  return sendJson(res, 200, { success: true, message: '加入工会成功', guildId });
}

async function guildLeave(req, res, guildId) {
  const { playerId } = req.body || {};
  if (!playerId) return sendJson(res, 400, { success: false, error: '缺少必要参数' });

  const guildsCollection = await getCollection('guilds');
  const playersCollection = await getCollection('players');

  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });
  if (guild.leaderId === playerId) return sendJson(res, 400, { success: false, error: '会长不能直接退出工会' });

  const member = (guild.members || []).find(m => m.playerId === playerId);
  if (!member) return sendJson(res, 400, { success: false, error: '你不在该工会中' });

  const player = await playersCollection.findOne({ playerId });
  await guildsCollection.updateOne({ guildId }, {
    $pull: { members: { playerId } },
    $set: { updatedAt: new Date() },
    $inc: { 'stats.memberCount': -1, 'stats.totalPower': -(player?.power || 0) },
  });
  await playersCollection.updateOne({ playerId }, { $set: { guildId: null } });

  return sendJson(res, 200, { success: true, message: '退出工会成功' });
}

async function guildKick(req, res, guildId) {
  const { leaderId, targetPlayerId } = req.body || {};
  if (!leaderId || !targetPlayerId) return sendJson(res, 400, { success: false, error: 'Missing required parameters' });

  const guildsCollection = await getCollection('guilds');
  const playersCollection = await getCollection('players');

  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: 'Guild not found' });

  const operator = (guild.members || []).find(m => m.playerId === leaderId);
  if (!operator || (operator.role !== 'leader' && operator.role !== 'elder')) {
    return sendJson(res, 403, { success: false, error: 'No permission' });
  }

  const targetMember = (guild.members || []).find(m => m.playerId === targetPlayerId);
  if (!targetMember) return sendJson(res, 404, { success: false, error: 'Target member not found' });
  if (targetMember.role === 'leader') return sendJson(res, 400, { success: false, error: 'Cannot kick leader' });

  const targetPlayer = await playersCollection.findOne({ playerId: targetPlayerId });
  await guildsCollection.updateOne({ guildId }, {
    $pull: { members: { playerId: targetPlayerId } },
    $set: { updatedAt: new Date() },
    $inc: { 'stats.memberCount': -1, 'stats.totalPower': -(targetPlayer?.power || 0) },
  });
  await playersCollection.updateOne({ playerId: targetPlayerId }, { $set: { guildId: null } });

  return sendJson(res, 200, { success: true, message: 'Kick success' });
}

async function guildPromote(req, res, guildId) {
  const { leaderId, targetPlayerId } = req.body || {};
  if (!leaderId || !targetPlayerId) return sendJson(res, 400, { success: false, error: 'Missing required parameters' });

  const guildsCollection = await getCollection('guilds');
  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: 'Guild not found' });
  if (guild.leaderId !== leaderId) return sendJson(res, 403, { success: false, error: 'Only leader can promote elders' });

  const targetMember = (guild.members || []).find(m => m.playerId === targetPlayerId);
  if (!targetMember) return sendJson(res, 404, { success: false, error: 'Target member not found' });
  if (targetMember.role === 'leader') return sendJson(res, 400, { success: false, error: 'Leader cannot be promoted' });

  await guildsCollection.updateOne(
    { guildId, 'members.playerId': targetPlayerId },
    { $set: { 'members.$.role': 'elder', updatedAt: new Date() } }
  );

  return sendJson(res, 200, { success: true, message: 'Promote success' });
}

async function guildDemote(req, res, guildId) {
  const { leaderId, targetPlayerId } = req.body || {};
  if (!leaderId || !targetPlayerId) return sendJson(res, 400, { success: false, error: 'Missing required parameters' });

  const guildsCollection = await getCollection('guilds');
  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: 'Guild not found' });
  if (guild.leaderId !== leaderId) return sendJson(res, 403, { success: false, error: 'Only leader can demote elders' });

  const targetMember = (guild.members || []).find(m => m.playerId === targetPlayerId);
  if (!targetMember) return sendJson(res, 404, { success: false, error: 'Target member not found' });
  if (targetMember.role === 'leader') return sendJson(res, 400, { success: false, error: 'Cannot demote leader' });

  await guildsCollection.updateOne(
    { guildId, 'members.playerId': targetPlayerId },
    { $set: { 'members.$.role': 'member', updatedAt: new Date() } }
  );

  return sendJson(res, 200, { success: true, message: 'Demote success' });
}

async function guildTransferLeader(req, res, guildId) {
  const { leaderId, targetPlayerId } = req.body || {};
  if (!leaderId || !targetPlayerId) return sendJson(res, 400, { success: false, error: 'Missing required parameters' });
  if (leaderId === targetPlayerId) return sendJson(res, 400, { success: false, error: 'Cannot transfer to self' });

  const guildsCollection = await getCollection('guilds');
  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: 'Guild not found' });
  if (guild.leaderId !== leaderId) return sendJson(res, 403, { success: false, error: 'Only leader can transfer leadership' });

  const targetMember = (guild.members || []).find(m => m.playerId === targetPlayerId);
  if (!targetMember) return sendJson(res, 404, { success: false, error: 'Target member not found' });

  await guildsCollection.updateOne(
    { guildId },
    {
      $set: {
        leaderId: targetPlayerId,
        'members.$[oldLeader].role': 'elder',
        'members.$[newLeader].role': 'leader',
        updatedAt: new Date(),
      },
    },
    {
      arrayFilters: [
        { 'oldLeader.playerId': leaderId },
        { 'newLeader.playerId': targetPlayerId },
      ],
    }
  );

  return sendJson(res, 200, { success: true, message: 'Transfer success' });
}

async function guildDonate(req, res, guildId) {
  const { playerId, amount } = req.body || {};
  if (!playerId || !amount || amount <= 0) return sendJson(res, 400, { success: false, error: '参数错误' });

  const guildsCollection = await getCollection('guilds');
  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

  await guildsCollection.updateOne(
    { guildId, 'members.playerId': playerId },
    {
      $inc: { 'treasury.spiritStones': amount, 'members.$.contribution': amount },
      $set: { updatedAt: new Date() },
    }
  );

  return sendJson(res, 200, { success: true, message: '捐献成功', contribution: amount });
}

async function guildContributionRanking(req, res, guildId) {
  const guildsCollection = await getCollection('guilds');
  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

  const ranking = (guild.members || [])
    .sort((a, b) => (b.contribution || 0) - (a.contribution || 0))
    .map((member, index) => ({
      rank: index + 1,
      playerId: member.playerId,
      name: member.name,
      role: member.role,
      contribution: member.contribution || 0,
    }));

  return sendJson(res, 200, { success: true, ranking });
}

async function guildGetTreasury(req, res, guildId) {
  const guildsCollection = await getCollection('guilds');
  const guild = await guildsCollection.findOne({ guildId });
  if (!guild) return sendJson(res, 404, { success: false, error: '工会不存在' });

  return sendJson(res, 200, {
    success: true,
    treasury: guild.treasury || { spiritStones: 0, items: [] },
  });
}

// ==================== 任务相关 ====================

async function tasksGet(req, res, playerId) {
  const tasksCollection = await getCollection('player_tasks');
  const playerTasks = await tasksCollection.findOne({ playerId });

  if (!playerTasks) {
    return sendJson(res, 200, { success: true, data: { playerId, tasks: [], lastUpdated: new Date().toISOString() } });
  }
  return sendJson(res, 200, { success: true, data: playerTasks });
}

async function tasksUpdate(req, res, playerId) {
  const { tasks } = req.body || {};
  const tasksCollection = await getCollection('player_tasks');

  const result = await tasksCollection.updateOne(
    { playerId },
    { $set: { tasks, lastUpdated: new Date().toISOString() } },
    { upsert: true }
  );

  return sendJson(res, 200, { success: true, message: '任务进度已更新', data: { playerId, modified: result.modifiedCount, upserted: result.upsertedCount } });
}

async function tasksClaim(req, res, playerId) {
  const { taskId } = req.body || {};
  const tasksCollection = await getCollection('player_tasks');
  const playerTasks = await tasksCollection.findOne({ playerId });

  if (!playerTasks) return sendJson(res, 404, { success: false, error: '未找到玩家任务数据' });

  const taskIndex = (playerTasks.tasks || []).findIndex(t => t.taskId === taskId);
  if (taskIndex === -1) return sendJson(res, 404, { success: false, error: '未找到该任务' });

  playerTasks.tasks[taskIndex].status = 'claimed';
  playerTasks.tasks[taskIndex].claimedAt = new Date().toISOString();

  await tasksCollection.updateOne({ playerId }, { $set: { tasks: playerTasks.tasks, lastUpdated: new Date().toISOString() } });
  return sendJson(res, 200, { success: true, message: '任务奖励已领取', data: { taskId, status: 'claimed' } });
}

// ==================== 成就相关 ====================

async function achievementsGet(req, res, playerId) {
  const achievementsCollection = await getCollection('player_achievements');
  const playerAchievements = await achievementsCollection.findOne({ playerId });

  if (!playerAchievements) {
    return sendJson(res, 200, { success: true, data: { playerId, achievements: [], lastUpdated: new Date().toISOString() } });
  }
  return sendJson(res, 200, { success: true, data: playerAchievements });
}

async function achievementsUpdate(req, res, playerId) {
  const { achievements } = req.body || {};
  const achievementsCollection = await getCollection('player_achievements');

  const result = await achievementsCollection.updateOne(
    { playerId },
    { $set: { achievements, lastUpdated: new Date().toISOString() } },
    { upsert: true }
  );

  return sendJson(res, 200, { success: true, message: '成就进度已更新', data: { playerId, modified: result.modifiedCount, upserted: result.upsertedCount } });
}

async function achievementsClaim(req, res, playerId) {
  const { achievementId } = req.body || {};
  const achievementsCollection = await getCollection('player_achievements');
  const playerAchievements = await achievementsCollection.findOne({ playerId });

  if (!playerAchievements) return sendJson(res, 404, { success: false, error: '未找到玩家成就数据' });

  const achievementIndex = (playerAchievements.achievements || []).findIndex(a => a.id === achievementId);
  if (achievementIndex === -1) return sendJson(res, 404, { success: false, error: '未找到该成就' });

  playerAchievements.achievements[achievementIndex].claimed = true;
  playerAchievements.achievements[achievementIndex].claimedAt = new Date().toISOString();

  await achievementsCollection.updateOne({ playerId }, { $set: { achievements: playerAchievements.achievements, lastUpdated: new Date().toISOString() } });
  return sendJson(res, 200, { success: true, message: '成就奖励已领取', data: { achievementId, claimed: true } });
}

// ==================== 主路由 ====================

const routes = {
  // 账号
  'POST /api/account/register': accountRegister,
  'POST /api/account/login': accountLogin,
  'POST /api/account/change-password': accountChangePassword,
  // 玩家
  'POST /api/player/register': playerRegister,
  'GET /api/player/:playerId': playerGetInfo,
  'PUT /api/player/:playerId': playerUpdateInfo,
  'POST /api/player/:playerId/batch-update': playerBatchUpdate,
  // 工会
  'POST /api/guild/create': guildCreate,
  'GET /api/guild/search': guildSearch,
  'GET /api/guild/ranking': guildRanking,
  'GET /api/guild/:guildId': guildGetInfo,
  'POST /api/guild/:guildId/join': guildJoin,
  'POST /api/guild/:guildId/leave': guildLeave,
  'POST /api/guild/:guildId/kick': guildKick,
  'POST /api/guild/:guildId/promote': guildPromote,
  'POST /api/guild/:guildId/demote': guildDemote,
  'POST /api/guild/:guildId/transfer-leader': guildTransferLeader,
  'POST /api/guild/:guildId/donate': guildDonate,
  'GET /api/guild/:guildId/treasury': guildGetTreasury,
  'GET /api/guild/:guildId/contribution-ranking': guildContributionRanking,
  // 任务
  'GET /api/tasks/:playerId': tasksGet,
  'POST /api/tasks/:playerId/progress': tasksUpdate,
  'POST /api/tasks/:playerId/claim': tasksClaim,
  // 成就
  'GET /api/achievements/:playerId': achievementsGet,
  'POST /api/achievements/:playerId/progress': achievementsUpdate,
  'POST /api/achievements/:playerId/claim': achievementsClaim,
};

module.exports = async (req, res) => {
  // 设置 CORS
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') {
    res.statusCode = 200;
    res.end();
    return;
  }

  const url = req.url || '/';
  const method = req.method;

  // 根端点
  if (url === '/' || url === '/api') {
    return sendJson(res, 200, {
      success: true, message: '修仙之路 HTTP API (Vercel) 运行中', version: '1.0.0',
      timestamp: new Date().toISOString(),
      endpoints: { account: '/api/account', player: '/api/player', guild: '/api/guild', tasks: '/api/tasks', achievements: '/api/achievements' },
    });
  }

  // 解析路径和参数
  const urlParts = url.split('?');
  const pathname = urlParts[0];
  const queryParams = new URLSearchParams(urlParts[1] || '');
  const query = Object.fromEntries(queryParams.entries());

  // 读取 body
  let body = {};
  if (method === 'POST' || method === 'PUT') {
    try {
      const chunks = [];
      for await (const chunk of req) {
        chunks.push(chunk);
      }
      const data = Buffer.concat(chunks).toString();
      if (data) body = JSON.parse(data);
    } catch (e) {
      body = {};
    }
  }

  req.body = body;
  req.query = query;

  // 匹配路由 (支持动态参数)
  let handler = null;
  let params = {};

  // 先尝试精确匹配
  const exactKey = `${method} ${pathname}`;
  if (routes[exactKey]) {
    handler = routes[exactKey];
  } else {
    // 尝试模式匹配
    for (const [routeKey, routeHandler] of Object.entries(routes)) {
      const [routeMethod, routePath] = routeKey.split(' ');
      if (routeMethod !== method) continue;

      // 将 :param 转换为正则
      const pattern = routePath.replace(/:([^/]+)/g, '([^/]+)');
      const regex = new RegExp(`^${pattern}$`);
      const match = pathname.match(regex);

      if (match) {
        handler = routeHandler;
        // 提取参数名和值
        const paramNames = [...routePath.matchAll(/:([^/]+)/g)].map(m => m[1]);
        paramNames.forEach((name, i) => {
          params[name] = match[i + 1];
        });
        break;
      }
    }
  }

  if (handler) {
    try {
      // 合并参数到 query
      Object.assign(req.query, params);
      await handler(req, res, ...Object.values(params));
    } catch (error) {
      console.error('Handler error:', error);
      sendJson(res, 500, { success: false, error: '服务器内部错误', message: error.message });
    }
  } else {
    sendJson(res, 404, { success: false, error: '接口不存在', path: pathname });
  }
};
