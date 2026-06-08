const { v4: uuidv4 } = require('uuid');
const { getCollection } = require('../config/database');

/**
 * Socket.IO 事件处理器
 * 处理实时通信功能：工会聊天、地图多人等
 */
function initializeSocketHandlers(io) {
  console.log('🔌 初始化 Socket.IO 处理器...');

  // 在线用户统计
  const onlineUsers = new Map(); // playerId -> { socketId, playerName, guildId, mapId }

  // 世界Boss状态（简单内存实现）
  const worldBoss = {
    bossId: 'world_boss_1',
    name: '上古魔龙',
    level: 10,
    maxHp: 500000,
    currentHp: 500000,
    status: 'alive', // alive / dead
    nextRespawnAt: null,
  };

  // 玩家伤害统计: playerId -> { name, damage }
  const bossDamage = new Map();

  function getBossStatePayload() {
    const ranking = Array.from(bossDamage.entries())
      .map(([playerId, info]) => ({
        playerId,
        name: info.name,
        damage: info.damage,
      }))
      .sort((a, b) => b.damage - a.damage)
      .map((entry, index) => ({
        ...entry,
        rank: index + 1,
      }));

    return {
      bossId: worldBoss.bossId,
      name: worldBoss.name,
      level: worldBoss.level,
      currentHp: worldBoss.currentHp,
      maxHp: worldBoss.maxHp,
      status: worldBoss.status,
      nextRespawnAt: worldBoss.nextRespawnAt,
      ranking,
    };
  }

  function broadcastBossState() {
    io.to('world_boss_room').emit('boss_state', getBossStatePayload());
  }

  io.on('connection', (socket) => {
    console.log(`✅ 新连接: ${socket.id}`);

    // ==================== 工会聊天系统 ====================

    /**
     * 加入工会聊天室
     */
    socket.on('join_guild_chat', async (data) => {
      try {
        const { guildId, playerId, playerName } = data;
        
        if (!guildId || !playerId || !playerName) {
          socket.emit('error', { message: '缺少必要参数' });
          return;
        }

        // 加入工会房间
        socket.join(`guild_${guildId}`);
        
        // 保存用户信息
        socket.guildId = guildId;
        socket.playerId = playerId;
        socket.playerName = playerName;
        
        // 更新在线用户列表
        onlineUsers.set(playerId, {
          socketId: socket.id,
          playerId: playerId, // 🔧 添加playerId字段
          playerName,
          guildId,
          mapId: null,
          position: null,
        });

        console.log(`👥 ${playerName} 加入工会聊天室: ${guildId}`);
        console.log(`📊 当前在线用户数: ${onlineUsers.size}`);

        // 通知其他成员有新成员上线
        socket.to(`guild_${guildId}`).emit('member_online', {
          playerId,
          playerName,
          timestamp: new Date(),
        });

        // 发送当前在线成员列表
        const guildMembers = Array.from(onlineUsers.values())
          .filter(user => user.guildId === guildId)
          .map(user => ({
            playerId: user.playerId,
            playerName: user.playerName,
          }));
        
        socket.emit('online_members', { members: guildMembers });

      } catch (error) {
        console.error('❌ 加入工会聊天失败:', error);
        socket.emit('error', { message: '加入聊天室失败' });
      }
    });

    /**
     * 发送工会聊天消息
     */
    socket.on('send_guild_message', async (data) => {
      try {
        const { guildId, message } = data;
        const { playerId, playerName } = socket;

        if (!guildId || !message || !playerId || !playerName) {
          socket.emit('error', { message: '缺少必要参数' });
          return;
        }

        // 验证消息长度
        if (message.length > 200) {
          socket.emit('error', { message: '消息过长' });
          return;
        }

        // 创建消息对象
        const chatMessage = {
          messageId: uuidv4(),
          playerId,
          playerName,
          message: message.trim(),
          timestamp: new Date(),
        };

        // 保存到数据库
        const guildsCollection = getCollection('guilds');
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
          socket.emit('error', { message: 'Guild not found' });
          return;
        }

        console.log(`💬 [${guildId}] ${playerName}: ${message}`);

        // 实时广播给工会所有成员（包括发送者）
        io.to(`guild_${guildId}`).emit('new_guild_message', chatMessage);

      } catch (error) {
        console.error('❌ 发送消息失败:', error);
        socket.emit('error', { message: '发送消息失败' });
      }
    });

    /**
     * Broadcast a guild chat message that was already persisted through HTTP.
     */
    socket.on('broadcast_guild_message', (data) => {
      try {
        const { guildId, messageData } = data || {};

        if (!guildId || !messageData || !messageData.messageId) {
          socket.emit('error', { message: 'Missing required parameters' });
          return;
        }

        io.to(`guild_${guildId}`).emit('new_guild_message', messageData);
      } catch (error) {
        console.error('Failed to broadcast guild message:', error);
        socket.emit('error', { message: 'Failed to broadcast message' });
      }
    });

    /**
     * Leave guild chat room.
     */
    socket.on('leave_guild_chat', (data) => {
      try {
        const { guildId } = data;
        const { playerId, playerName } = socket;

        if (guildId && playerId) {
          socket.leave(`guild_${guildId}`);
          
          // 通知其他成员
          socket.to(`guild_${guildId}`).emit('member_offline', {
            playerId,
            playerName,
            timestamp: new Date(),
          });

          console.log(`👋 ${playerName} 离开工会聊天室: ${guildId}`);
        }
      } catch (error) {
        console.error('❌ 离开工会聊天失败:', error);
      }
    });

    // ==================== 地图多人系统（预留接口）====================

    /**
     * 加入地图房间
     */
    socket.on('join_map', async (data) => {
      try {
        const { mapId, playerId, playerName, position, level } = data;
        
        console.log(`📥 收到加入地图请求:`, { mapId, playerId, playerName, position, level });
        
        if (!mapId || !playerId || !playerName) {
          console.log(`⚠️ 加入地图参数不完整`);
          socket.emit('error', { message: '缺少必要参数' });
          return;
        }

        // 加入地图房间
        socket.join(`map_${mapId}`);
        
        // 保存信息到socket对象
        socket.mapId = mapId;
        socket.playerId = playerId;
        socket.playerName = playerName;
        socket.position = position || { x: 0, y: 0 };
        socket.level = level || 1; // 🆕 保存等级

        console.log(`✅ Socket信息已保存: playerId=${socket.playerId}, playerName=${socket.playerName}`);

        // 更新在线用户（如果不存在则创建）
        let user = onlineUsers.get(playerId);
        if (!user) {
          // 玩家不在列表中，创建新条目
          console.log(`🆕 创建新的在线用户记录: ${playerName}`);
          user = {
            socketId: socket.id,
            playerId: playerId, // 🔧 添加playerId字段
            playerName,
            guildId: socket.guildId || null,
            mapId: null,
            position: null,
            level: level || 1, // 🆕 添加等级
          };
          onlineUsers.set(playerId, user);
        }
        
        // 更新地图、位置和等级信息
        user.mapId = mapId;
        user.position = position || { x: 0, y: 0 }; // 保存位置
        user.level = level || 1; // 🆕 更新等级
        user.socketId = socket.id; // 更新socketId（防止重连后ID变化）

        console.log(`🗺️ ${playerName} 进入地图: ${mapId}`);
        console.log(`📊 当前在线用户列表:`, Array.from(onlineUsers.entries()).map(([id, user]) => `${user.playerName}(${id}) - mapId: ${user.mapId}`));

        // 通知其他玩家
        socket.to(`map_${mapId}`).emit('player_joined_map', {
          playerId,
          playerName,
          level: socket.level, // 🆕 包含等级
          position: socket.position,
        });

        // 获取地图中的其他玩家
        const allUsers = Array.from(onlineUsers.values());
        console.log(`🔍 过滤前的用户数: ${allUsers.length}`);
        const mapPlayers = allUsers
          .filter(user => {
            const match = user.mapId === mapId && user.playerId !== playerId;
            console.log(`   检查用户 ${user.playerName}: mapId=${user.mapId}, playerId=${user.playerId}, 匹配=${match}`);
            return match;
          })
          .map(user => ({
            playerId: user.playerId,
            playerName: user.playerName,
            level: user.level || 1, // 🆕 包含等级
            position: user.position || { x: 0, y: 0 }, // 包含位置信息
          }));

        console.log(`📋 发送地图玩家列表给 ${playerName}: ${mapPlayers.length} 个玩家`, mapPlayers.map(p => `${p.playerName} at (${p.position.x}, ${p.position.y})`));
        socket.emit('map_players', { players: mapPlayers });

      } catch (error) {
        console.error('❌ 加入地图失败:', error);
        socket.emit('error', { message: '加入地图失败' });
      }
    });

    /**
     * 玩家移动
     */
    socket.on('player_move', (data) => {
      try {
        const { mapId, position } = data;
        const { playerId, playerName } = socket;

        //console.log(`📍 收到移动事件: mapId=${mapId}, playerId=${playerId}, position=`, position);

        if (!mapId || !position || !playerId) {
          console.log(`⚠️ 移动事件参数不完整: mapId=${mapId}, playerId=${playerId}, position=${position}`);
          return;
        }

        socket.position = position;
        
        // 同步更新 onlineUsers 中的位置
        const user = onlineUsers.get(playerId);
        if (user) {
          user.position = position;
        }

        //console.log(`📡 ${playerName} 移动到: (${position.x.toFixed(1)}, ${position.y.toFixed(1)})`);

        // 广播给地图中的其他玩家
        socket.to(`map_${mapId}`).emit('player_moved', {
          playerId,
          playerName,
          level: socket.level || 1,
          position,
        });

        //console.log(`✅ 已广播移动给地图 ${mapId} 的其他玩家`);

      } catch (error) {
        console.error('❌ 玩家移动失败:', error);
      }
    });

    /**
     * 离开地图
     */
    socket.on('leave_map', (data) => {
      try {
        const { mapId } = data;
        const { playerId, playerName } = socket;

        if (mapId && playerId) {
          socket.leave(`map_${mapId}`);

          // 🔧 清理 onlineUsers 中的地图信息，防止僵尸玩家残留
          const user = onlineUsers.get(playerId);
          if (user) {
            user.mapId = null;
            user.position = null;
          }

          // 通知其他玩家
          socket.to(`map_${mapId}`).emit('player_left_map', {
            playerId,
            playerName,
          });

          console.log(`🚪 ${playerName} 离开地图: ${mapId}`);
        }
      } catch (error) {
        console.error('❌ 离开地图失败:', error);
      }
    });

    /**
     * 🆕 定期清理僵尸玩家（socket 已断开但 onlineUsers 中仍有 mapId 的玩家）
     */
    setInterval(() => {
      for (const [playerId, user] of onlineUsers.entries()) {
        if (!user.mapId) continue;

        // 检查该玩家的 socket 是否仍然连接
        const userSocket = io.sockets.sockets.get(user.socketId);
        if (!userSocket || !userSocket.connected) {
          console.log(`🧹 清理僵尸玩家: ${user.playerName} (${playerId})`);
          io.to(`map_${user.mapId}`).emit('player_left_map', {
            playerId,
            playerName: user.playerName,
          });
          onlineUsers.delete(playerId);
        }
      }
    }, 60000); // 每分钟检查一次

    // ==================== 世界Boss系统 ====================

    // 加入世界Boss房间
    socket.on('join_boss_room', (data) => {
      try {
        const { playerId, playerName, level } = data || {};

        if (!playerId || !playerName) {
          socket.emit('error', { message: '缺少必要参数' });
          return;
        }

        socket.join('world_boss_room');

        // 保存玩家信息，方便后续使用
        socket.playerId = socket.playerId || playerId;
        socket.playerName = socket.playerName || playerName;
        socket.level = socket.level || level || 1;

        let user = onlineUsers.get(playerId);
        if (!user) {
          user = {
            socketId: socket.id,
            playerId,
            playerName,
            guildId: socket.guildId || null,
            mapId: socket.mapId || null,
            position: socket.position || null,
            level: socket.level || 1,
          };
          onlineUsers.set(playerId, user);
        } else {
          user.socketId = socket.id;
          user.playerName = playerName;
          user.level = socket.level || user.level || 1;
        }

        // 将当前Boss状态发送给新加入的玩家
        socket.emit('boss_state', getBossStatePayload());
        console.log(`🐲 玩家 ${playerName} 加入世界Boss房间`);
      } catch (error) {
        console.error('❌ 加入世界Boss房间失败:', error);
        socket.emit('error', { message: '加入世界Boss失败' });
      }
    });

    // 离开世界Boss房间
    socket.on('leave_boss_room', () => {
      try {
        socket.leave('world_boss_room');
        console.log(`🐲 玩家 ${socket.playerName || '未知'} 离开世界Boss房间`);
      } catch (error) {
        console.error('❌ 离开世界Boss房间失败:', error);
      }
    });

    // 攻击世界Boss
    socket.on('attack_boss', (data) => {
      try {
        if (worldBoss.status !== 'alive' || worldBoss.currentHp <= 0) {
          return;
        }

        const playerId = socket.playerId || (data && data.playerId);
        const playerName = socket.playerName || (data && data.playerName) || '未知玩家';
        const level = socket.level || (data && data.level) || 1;

        if (!playerId) {
          socket.emit('error', { message: '无法识别玩家身份，攻击失败' });
          return;
        }

        // 简单伤害公式：基础值 + 等级加成 + 随机浮动
        const baseDamage = 100 + level * 10;
        const randomFactor = 0.8 + Math.random() * 0.4;
        const damage = Math.max(1, Math.round(baseDamage * randomFactor));

        worldBoss.currentHp = Math.max(0, worldBoss.currentHp - damage);

        let info = bossDamage.get(playerId);
        if (!info) {
          info = { name: playerName, damage: 0 };
        }
        info.damage += damage;
        bossDamage.set(playerId, info);

        //console.log(`⚔️ ${playerName} 对世界Boss造成 ${damage} 点伤害，剩余HP: ${worldBoss.currentHp}/${worldBoss.maxHp}`);

        // Boss被击杀
        if (worldBoss.currentHp <= 0 && worldBoss.status === 'alive') {
          worldBoss.currentHp = 0;
          worldBoss.status = 'dead';
          const respawnDelayMs = 10 * 60 * 1000; // 10分钟重生
          worldBoss.nextRespawnAt = Date.now() + respawnDelayMs;

          const statePayload = getBossStatePayload();
          io.to('world_boss_room').emit('boss_defeated', statePayload);

          const ranking = statePayload.ranking || [];
          const totalDamage = ranking.reduce((sum, entry) => sum + (entry.damage || 0), 0) || 1;
          const baseStones = 5000;
          const baseExp = 20000;

          // 按伤害占比分配奖励
          ranking.forEach((entry) => {
            const user = onlineUsers.get(entry.playerId);
            if (!user || !user.socketId) return;

            const ratio = entry.damage / totalDamage;
            const stones = Math.max(1, Math.round(baseStones * ratio));
            const exp = Math.max(1, Math.round(baseExp * ratio));

            io.to(user.socketId).emit('boss_reward', {
              bossId: worldBoss.bossId,
              playerId: entry.playerId,
              rewards: {
                spiritStones: stones,
                exp,
              },
            });
          });

          console.log('🧾 世界Boss战斗结束，奖励已发放，等待重生...');

          // 10分钟后重生
          setTimeout(() => {
            try {
              worldBoss.currentHp = worldBoss.maxHp;
              worldBoss.status = 'alive';
              worldBoss.nextRespawnAt = null;
              bossDamage.clear();
              io.to('world_boss_room').emit('boss_respawned', getBossStatePayload());
              console.log('🐲 世界Boss已重生');
            } catch (error) {
              console.error('❌ 重生世界Boss失败:', error);
            }
          }, respawnDelayMs);
        } else {
          // 正常战斗中，广播最新状态
          broadcastBossState();
        }
      } catch (error) {
        console.error('❌ 攻击世界Boss失败:', error);
        socket.emit('error', { message: '攻击Boss失败' });
      }
    });

    // ==================== 连接管理 ====================

    /**
     * 心跳检测
     */
    socket.on('ping', () => {
      socket.emit('pong');
    });

    /**
     * 断开连接
     */
    socket.on('disconnect', () => {
      try {
        const { playerId, playerName, guildId, mapId } = socket;

        console.log(`❌ 断开连接: ${socket.id} (${playerName || '未知'})`);

        // 从在线用户列表移除
        if (playerId) {
          onlineUsers.delete(playerId);
        }

        // 通知工会成员
        if (guildId && playerId) {
          socket.to(`guild_${guildId}`).emit('member_offline', {
            playerId,
            playerName,
            timestamp: new Date(),
          });
        }

        // 通知地图玩家
        if (mapId && playerId) {
          socket.to(`map_${mapId}`).emit('player_left_map', {
            playerId,
            playerName,
          });
        }

        console.log(`📊 当前在线用户数: ${onlineUsers.size}`);

      } catch (error) {
        console.error('❌ 处理断开连接失败:', error);
      }
    });

    /**
     * 错误处理
     */
    socket.on('error', (error) => {
      console.error('❌ Socket错误:', error);
    });
  });

  // 世界Boss简单AI：定期对房间中的随机玩家发起攻击
  setInterval(() => {
    try {
      if (worldBoss.status !== 'alive') return;

      const room = io.sockets.adapter.rooms.get('world_boss_room');
      if (!room || room.size === 0) {
        return;
      }

      const socketIds = Array.from(room);
      const targetSocketId = socketIds[Math.floor(Math.random() * socketIds.length)];
      const targetSocket = io.sockets.sockets.get(targetSocketId);
      if (!targetSocket) return;

      const targetId = targetSocket.playerId || targetSocket.playerName;
      if (!targetId) return;

      const damage = Math.floor(200 + Math.random() * 200);

      io.to('world_boss_room').emit('boss_attack', {
        targets: [
          {
            playerId: targetId,
            damage,
          },
        ],
        skillName: '龙息',
        timestamp: Date.now(),
      });
    } catch (error) {
      console.error('❌ 世界Boss攻击玩家失败:', error);
    }
  }, 5000);

  // 定期清理统计信息
  setInterval(() => {
    console.log(`📊 Socket.IO 状态 - 在线用户: ${onlineUsers.size}`);
  }, 60000); // 每分钟输出一次

  console.log('✅ Socket.IO 处理器初始化完成');
}

module.exports = { initializeSocketHandlers };
