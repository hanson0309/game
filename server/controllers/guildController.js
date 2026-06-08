const { getCollection } = require('../config/database');
const { v4: uuidv4 } = require('uuid');

/**
 * 创建工会
 */
async function createGuild(req, res) {
  try {
    const { name, leaderId } = req.body;

    if (!name || !leaderId) {
      return res.status(400).json({
        success: false,
        error: '缺少必要参数: name 和 leaderId',
      });
    }

    const guildsCollection = getCollection('guilds');
    const playersCollection = getCollection('players');

    // 检查玩家是否存在
    const player = await playersCollection.findOne({ playerId: leaderId });
    if (!player) {
      return res.status(404).json({
        success: false,
        error: '玩家不存在',
      });
    }

    // 检查玩家是否已加入工会
    if (player.guildId) {
      return res.status(400).json({
        success: false,
        error: '你已经加入了工会',
      });
    }

    // 检查工会名是否已存在
    const existingGuild = await guildsCollection.findOne({ name });
    if (existingGuild) {
      return res.status(400).json({
        success: false,
        error: '工会名已存在',
      });
    }

    // 创建工会
    const guildId = uuidv4();
    const now = new Date();
    const newGuild = {
      guildId,
      name,
      leaderId,
      level: 1,
      exp: 0,
      members: [{
        playerId: leaderId,
        name: player.name,
        role: 'leader',
        contribution: 0,
        joinedAt: now,
        joinTime: now,
        lastActiveTime: now,
      }],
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

    // 更新玩家的工会ID
    await playersCollection.updateOne(
      { playerId: leaderId },
      { $set: { guildId } }
    );

    console.log(`🏰 新工会创建: ${name} (${guildId})`);

    res.json({
      success: true,
      message: '工会创建成功',
      guild: newGuild,
    });
  } catch (error) {
    console.error('❌ 创建工会失败:', error);
    res.status(500).json({
      success: false,
      error: '创建工会失败',
      message: error.message,
    });
  }
}

/**
 * 搜索工会
 */
async function searchGuilds(req, res) {
  try {
    const { keyword, page = 1, limit = 10 } = req.query;
    const guildsCollection = getCollection('guilds');

    let query = {};
    if (keyword) {
      query.name = { $regex: keyword, $options: 'i' };
    }

    const skip = (parseInt(page) - 1) * parseInt(limit);
    const guilds = await guildsCollection
      .find(query)
      .sort({ 'stats.totalPower': -1 })
      .skip(skip)
      .limit(parseInt(limit))
      .toArray();

    const total = await guildsCollection.countDocuments(query);

    res.json({
      success: true,
      guilds: guilds.map(g => ({
        guildId: g.guildId,
        name: g.name,
        level: g.level,
        exp: g.exp || 0,
        leaderId: g.leaderId,
        members: g.members.map(m => ({
          playerId: m.playerId,
          name: m.name || m.playerName,
          role: m.role,
          joinTime: m.joinedAt || m.joinTime,
          contribution: m.contribution || 0,
          lastActiveTime: m.lastActiveTime || m.joinedAt || m.joinTime,
        })),
        maxMembers: g.maxMembers || 20,
        announcement: g.announcement || '',
        treasury: {
          spiritStones: g.treasury?.spiritStones || 0,
          items: g.treasury?.items || [],
        },
        stats: {
          totalPower: g.stats?.totalPower || 0,
          weeklyActivity: g.stats?.weeklyActivity || 0,
        },
        createdAt: g.createdAt,
        updatedAt: g.updatedAt,
      })),
      pagination: {
        page: parseInt(page),
        limit: parseInt(limit),
        total,
        totalPages: Math.ceil(total / parseInt(limit)),
      },
    });
  } catch (error) {
    console.error('❌ 搜索工会失败:', error);
    res.status(500).json({
      success: false,
      error: '搜索工会失败',
      message: error.message,
    });
  }
}

/**
 * 获取工会详情
 */
async function getGuildInfo(req, res) {
  try {
    const { guildId } = req.params;
    const guildsCollection = getCollection('guilds');
    const playersCollection = getCollection('players');

    const guild = await guildsCollection.findOne({ guildId });

    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    // 获取所有成员的最新战力
    const memberIds = guild.members.map(m => m.playerId);
    const players = await playersCollection.find({ 
      playerId: { $in: memberIds } 
    }).toArray();
    
    // 创建玩家战力映射
    const playerPowerMap = {};
    players.forEach(p => {
      playerPowerMap[p.playerId] = p.power || 0;
    });
    
    // 计算总战力
    let totalPower = 0;
    players.forEach(p => {
      totalPower += p.power || 0;
    });

    // 格式化工会数据
    const formattedGuild = {
      guildId: guild.guildId,
      name: guild.name,
      level: guild.level,
      exp: guild.exp || 0,
      leaderId: guild.leaderId,
      members: guild.members.map(m => ({
        playerId: m.playerId,
        name: m.name || m.playerName,
        role: m.role,
        joinTime: m.joinedAt || m.joinTime,
        contribution: m.contribution || 0,
        lastActiveTime: m.lastActiveTime || m.joinedAt || m.joinTime,
      })),
      maxMembers: guild.maxMembers || 20,
      announcement: guild.announcement || '',
      treasury: {
        spiritStones: guild.treasury?.spiritStones || 0,
        items: guild.treasury?.items || [],
      },
      stats: {
        totalPower: totalPower,  // 使用实时计算的总战力
        weeklyActivity: guild.stats?.weeklyActivity || 0,
      },
      createdAt: guild.createdAt,
      updatedAt: guild.updatedAt,
    };
    
    // 更新数据库中的总战力
    await guildsCollection.updateOne(
      { guildId },
      { 
        $set: { 
          'stats.totalPower': totalPower,
          updatedAt: new Date(),
        } 
      }
    );

    res.json({
      success: true,
      guild: formattedGuild,
    });
  } catch (error) {
    console.error('❌ 获取工会信息失败:', error);
    res.status(500).json({
      success: false,
      error: '获取工会信息失败',
      message: error.message,
    });
  }
}

/**
 * 加入工会
 */
async function joinGuild(req, res) {
  try {
    const { guildId } = req.params;
    const { playerId } = req.body;

    const guildsCollection = getCollection('guilds');
    const playersCollection = getCollection('players');

    // 检查玩家
    const player = await playersCollection.findOne({ playerId });
    if (!player) {
      return res.status(404).json({
        success: false,
        error: '玩家不存在',
      });
    }

    if (player.guildId) {
      return res.status(400).json({
        success: false,
        error: '你已经加入了工会',
      });
    }

    // 检查工会
    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    // 添加成员
    const newMember = {
      playerId,
      name: player.name,
      role: 'member',
      contribution: 0,
      joinedAt: new Date(),
    };

    await guildsCollection.updateOne(
      { guildId },
      {
        $push: { members: newMember },
        $inc: { 'stats.memberCount': 1, 'stats.totalPower': player.power || 0 },
        $set: { updatedAt: new Date() },
      }
    );

    // 更新玩家
    await playersCollection.updateOne(
      { playerId },
      { $set: { guildId } }
    );

    console.log(`👥 ${player.name} 加入工会: ${guild.name}`);

    res.json({
      success: true,
      message: '加入工会成功',
    });
  } catch (error) {
    console.error('❌ 加入工会失败:', error);
    res.status(500).json({
      success: false,
      error: '加入工会失败',
      message: error.message,
    });
  }
}

/**
 * 退出工会
 */
async function leaveGuild(req, res) {
  try {
    const { guildId } = req.params;
    const { playerId } = req.body;

    const guildsCollection = getCollection('guilds');
    const playersCollection = getCollection('players');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    // 检查是否是会长
    if (guild.leaderId === playerId) {
      return res.status(400).json({
        success: false,
        error: '会长不能退出工会，请先转让会长或解散工会',
      });
    }

    const player = await playersCollection.findOne({ playerId });
    if (!player) {
      return res.status(404).json({
        success: false,
        error: '玩家不存在',
      });
    }

    // 移除成员
    await guildsCollection.updateOne(
      { guildId },
      {
        $pull: { members: { playerId } },
        $inc: { 'stats.memberCount': -1, 'stats.totalPower': -(player.power || 0) },
        $set: { updatedAt: new Date() },
      }
    );

    // 更新玩家
    await playersCollection.updateOne(
      { playerId },
      { $set: { guildId: null } }
    );

    console.log(`👋 ${player.name} 退出工会: ${guild.name}`);

    res.json({
      success: true,
      message: '退出工会成功',
    });
  } catch (error) {
    console.error('❌ 退出工会失败:', error);
    res.status(500).json({
      success: false,
      error: '退出工会失败',
      message: error.message,
    });
  }
}

/**
 * 踢出成员
 */
async function kickMember(req, res) {
  try {
    const { guildId } = req.params;
    const { leaderId, targetPlayerId } = req.body;

    const guildsCollection = getCollection('guilds');
    const playersCollection = getCollection('players');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    // 检查权限
    const leaderMember = guild.members.find(m => m.playerId === leaderId);
    if (!leaderMember || (leaderMember.role !== 'leader' && leaderMember.role !== 'elder')) {
      return res.status(403).json({
        success: false,
        error: '没有权限',
      });
    }

    const targetPlayer = await playersCollection.findOne({ playerId: targetPlayerId });
    if (!targetPlayer) {
      return res.status(404).json({
        success: false,
        error: '目标玩家不存在',
      });
    }

    // 移除成员
    await guildsCollection.updateOne(
      { guildId },
      {
        $pull: { members: { playerId: targetPlayerId } },
        $inc: { 'stats.memberCount': -1, 'stats.totalPower': -(targetPlayer.power || 0) },
        $set: { updatedAt: new Date() },
      }
    );

    await playersCollection.updateOne(
      { playerId: targetPlayerId },
      { $set: { guildId: null } }
    );

    console.log(`🚫 ${targetPlayer.name} 被踢出工会: ${guild.name}`);

    res.json({
      success: true,
      message: '踢出成功',
    });
  } catch (error) {
    console.error('❌ 踢出成员失败:', error);
    res.status(500).json({
      success: false,
      error: '踢出失败',
      message: error.message,
    });
  }
}

/**
 * 任命长老
 */
async function promoteMember(req, res) {
  try {
    const { guildId } = req.params;
    const { leaderId, targetPlayerId } = req.body;

    const guildsCollection = getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    if (guild.leaderId !== leaderId) {
      return res.status(403).json({
        success: false,
        error: '只有会长可以任命长老',
      });
    }

    await guildsCollection.updateOne(
      { guildId, 'members.playerId': targetPlayerId },
      {
        $set: { 'members.$.role': 'elder', updatedAt: new Date() },
      }
    );

    console.log(`⬆️ 成员被任命为长老: ${targetPlayerId}`);

    res.json({
      success: true,
      message: '任命成功',
    });
  } catch (error) {
    console.error('❌ 任命长老失败:', error);
    res.status(500).json({
      success: false,
      error: '任命失败',
      message: error.message,
    });
  }
}

/**
 * 撤销长老
 */
async function demoteMember(req, res) {
  try {
    const { guildId } = req.params;
    const { leaderId, targetPlayerId } = req.body;

    const guildsCollection = getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    if (guild.leaderId !== leaderId) {
      return res.status(403).json({
        success: false,
        error: '只有会长可以撤销长老',
      });
    }

    await guildsCollection.updateOne(
      { guildId, 'members.playerId': targetPlayerId },
      {
        $set: { 'members.$.role': 'member', updatedAt: new Date() },
      }
    );

    console.log(`⬇️ 长老被撤销: ${targetPlayerId}`);

    res.json({
      success: true,
      message: '撤销成功',
    });
  } catch (error) {
    console.error('❌ 撤销长老失败:', error);
    res.status(500).json({
      success: false,
      error: '撤销失败',
      message: error.message,
    });
  }
}

/**
 * 修改公告
 */
async function transferLeader(req, res) {
  try {
    const { guildId } = req.params;
    const { leaderId, targetPlayerId } = req.body;

    if (!leaderId || !targetPlayerId) {
      return res.status(400).json({
        success: false,
        error: 'Missing required parameters',
      });
    }

    if (leaderId === targetPlayerId) {
      return res.status(400).json({
        success: false,
        error: 'Cannot transfer to self',
      });
    }

    const guildsCollection = getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: 'Guild not found',
      });
    }

    if (guild.leaderId !== leaderId) {
      return res.status(403).json({
        success: false,
        error: 'Only leader can transfer leadership',
      });
    }

    const targetMember = guild.members.find(m => m.playerId === targetPlayerId);
    if (!targetMember) {
      return res.status(404).json({
        success: false,
        error: 'Target member not found',
      });
    }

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

    console.log(`Guild leader transferred: ${leaderId} -> ${targetPlayerId}`);

    res.json({
      success: true,
      message: 'Transfer success',
    });
  } catch (error) {
    console.error('Transfer leader failed:', error);
    res.status(500).json({
      success: false,
      error: 'Transfer failed',
      message: error.message,
    });
  }
}

async function updateAnnouncement(req, res) {
  try {
    const { guildId } = req.params;
    const { playerId, announcement } = req.body;

    const guildsCollection = getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    const member = guild.members.find(m => m.playerId === playerId);
    if (!member || (member.role !== 'leader' && member.role !== 'elder')) {
      return res.status(403).json({
        success: false,
        error: '没有权限',
      });
    }

    await guildsCollection.updateOne(
      { guildId },
      {
        $set: { announcement, updatedAt: new Date() },
      }
    );

    console.log(`📢 工会公告已更新: ${guild.name}`);

    res.json({
      success: true,
      message: '公告更新成功',
    });
  } catch (error) {
    console.error('❌ 更新公告失败:', error);
    res.status(500).json({
      success: false,
      error: '更新公告失败',
      message: error.message,
    });
  }
}

/**
 * 捐献灵石
 */
async function donateToGuild(req, res) {
  try {
    const { guildId } = req.params;
    const { playerId, amount } = req.body;

    if (!amount || amount <= 0) {
      return res.status(400).json({
        success: false,
        error: '捐献数量必须大于0',
      });
    }

    const guildsCollection = getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    // 更新工会仓库和成员贡献度
    await guildsCollection.updateOne(
      { guildId, 'members.playerId': playerId },
      {
        $inc: {
          'treasury.spiritStones': amount,
          'members.$.contribution': amount,
        },
        $set: { updatedAt: new Date() },
      }
    );

    console.log(`💰 ${playerId} 向工会捐献 ${amount} 灵石`);

    res.json({
      success: true,
      message: '捐献成功',
      contribution: amount,
    });
  } catch (error) {
    console.error('❌ 捐献失败:', error);
    res.status(500).json({
      success: false,
      error: '捐献失败',
      message: error.message,
    });
  }
}

/**
 * 获取工会仓库
 */
async function getGuildTreasury(req, res) {
  try {
    const { guildId } = req.params;
    const guildsCollection = getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    res.json({
      success: true,
      treasury: guild.treasury,
    });
  } catch (error) {
    console.error('❌ 获取工会仓库失败:', error);
    res.status(500).json({
      success: false,
      error: '获取失败',
      message: error.message,
    });
  }
}

/**
 * 发送聊天消息
 */
async function sendChatMessage(req, res) {
  try {
    const { guildId } = req.params;
    const { playerId, playerName, message } = req.body;

    if (!message || message.trim() === '') {
      return res.status(400).json({
        success: false,
        error: '消息不能为空',
      });
    }

    const guildsCollection = getCollection('guilds');

    const chatMessage = {
      messageId: uuidv4(),
      playerId,
      playerName,
      message: message.trim(),
      timestamp: new Date(),
    };

    const updateResult = await guildsCollection.updateOne(
      { guildId },
      {
        $push: {
          chatMessages: {
            $each: [chatMessage],
            $slice: -50, // 只保留最近50条消息
          },
        },
      }
    );

    if (updateResult.matchedCount === 0) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    console.log(`💬 ${playerName}: ${message}`);

    res.json({
      success: true,
      message: '发送成功',
      messageData: chatMessage,
    });
  } catch (error) {
    console.error('❌ 发送消息失败:', error);
    res.status(500).json({
      success: false,
      error: '发送失败',
      message: error.message,
    });
  }
}

/**
 * 获取聊天记录
 */
async function getChatMessages(req, res) {
  try {
    const { guildId } = req.params;
    const { limit = 50 } = req.query;

    const guildsCollection = getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    const messages = (guild.chatMessages || []).slice(-parseInt(limit));

    res.json({
      success: true,
      messages,
    });
  } catch (error) {
    console.error('❌ 获取聊天记录失败:', error);
    res.status(500).json({
      success: false,
      error: '获取失败',
      message: error.message,
    });
  }
}

/**
 * 获取工会排行榜
 */
async function getGuildRanking(req, res) {
  try {
    const { type = 'power', limit = 50 } = req.query;
    const guildsCollection = getCollection('guilds');

    let sortField = 'stats.totalPower';
    if (type === 'level') {
      sortField = 'level';
    } else if (type === 'members') {
      sortField = 'stats.memberCount';
    }

    const guilds = await guildsCollection
      .find({})
      .sort({ [sortField]: -1 })
      .limit(parseInt(limit))
      .toArray();

    const ranking = guilds.map((guild, index) => {
      // 查找会长信息
      const leader = guild.members.find(m => m.role === 'leader');
      const leaderName = leader ? (leader.name || leader.playerName) : '未知';
      
      return {
        rank: index + 1,
        guildId: guild.guildId,
        name: guild.name,
        level: guild.level,
        memberCount: guild.stats?.memberCount || guild.members.length,
        totalPower: guild.stats?.totalPower || 0,
        leaderId: guild.leaderId,
        leaderName: leaderName,
      };
    });

    res.json({
      success: true,
      ranking,
    });
  } catch (error) {
    console.error('❌ 获取排行榜失败:', error);
    res.status(500).json({
      success: false,
      error: '获取失败',
      message: error.message,
    });
  }
}

/**
 * 获取贡献度排行
 */
async function getContributionRanking(req, res) {
  try {
    const { guildId } = req.params;
    const guildsCollection = getCollection('guilds');

    const guild = await guildsCollection.findOne({ guildId });
    if (!guild) {
      return res.status(404).json({
        success: false,
        error: '工会不存在',
      });
    }

    const ranking = guild.members
      .sort((a, b) => b.contribution - a.contribution)
      .map((member, index) => ({
        rank: index + 1,
        playerId: member.playerId,
        name: member.playerName || member.name,  // 使用name字段，兼容两种格式
        role: member.role,
        contribution: member.contribution || 0,
      }));

    res.json({
      success: true,
      ranking,
    });
  } catch (error) {
    console.error('❌ 获取贡献度排行失败:', error);
    res.status(500).json({
      success: false,
      error: '获取失败',
      message: error.message,
    });
  }
}

module.exports = {
  createGuild,
  searchGuilds,
  getGuildInfo,
  joinGuild,
  leaveGuild,
  kickMember,
  promoteMember,
  demoteMember,
  transferLeader,
  updateAnnouncement,
  donateToGuild,
  getGuildTreasury,
  sendChatMessage,
  getChatMessages,
  getGuildRanking,
  getContributionRanking,
};
