const { v4: uuidv4 } = require('uuid');
const { getCollection } = require('../config/database');
const { attackBoss, getCurrentBossBattle } = require('../controllers/worldBossController');

/**
 * Socket.IO 事件处理器
 * 处理实时通信功能：工会聊天、地图多人等
 */
function initializeSocketHandlers(io) {
  console.log('🔌 初始化 Socket.IO 处理器...');

  // 在线用户统计
  const onlineUsers = new Map(); // playerId -> { socketId, playerName, guildId, mapId }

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
        await guildsCollection.updateOne(
          { guildId },
          {
            $push: {
              chatMessages: {
                $each: [chatMessage],
                $slice: -100, // 只保留最近100条消息
              },
            },
          }
        );

        console.log(`💬 [${guildId}] ${playerName}: ${message}`);

        // 实时广播给工会所有成员（包括发送者）
        io.to(`guild_${guildId}`).emit('new_guild_message', chatMessage);

      } catch (error) {
        console.error('❌ 发送消息失败:', error);
        socket.emit('error', { message: '发送消息失败' });
      }
    });

    /**
     * 离开工会聊天室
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

        console.log(`📍 收到移动事件: mapId=${mapId}, playerId=${playerId}, position=`, position);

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

        console.log(`📡 ${playerName} 移动到: (${position.x.toFixed(1)}, ${position.y.toFixed(1)})`);

        // 广播给地图中的其他玩家
        socket.to(`map_${mapId}`).emit('player_moved', {
          playerId,
          playerName,
          position,
        });

        console.log(`✅ 已广播移动给地图 ${mapId} 的其他玩家`);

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

    // ==================== 世界BOSS系统 ====================

    /**
     * 加入世界BOSS战斗
     */
    socket.on('join_world_boss', async (data) => {
      try {
        const { playerId, playerName, level } = data;
        
        console.log(`🐉 ${playerName} 加入世界BOSS战斗`);
        
        if (!playerId || !playerName) {
          socket.emit('error', { message: '缺少必要参数' });
          return;
        }

        // 加入世界BOSS房间
        socket.join('world_boss');
        
        // 保存信息到socket对象
        socket.playerId = playerId;
        socket.playerName = playerName;
        socket.playerLevel = level || 1;

        // 更新在线用户
        let user = onlineUsers.get(playerId);
        if (!user) {
          user = {
            socketId: socket.id,
            playerId: playerId,
            playerName,
            guildId: socket.guildId || null,
            mapId: null,
            position: null,
            level: level || 1,
          };
          onlineUsers.set(playerId, user);
        }

        // 发送当前BOSS状态
        const currentBattle = getCurrentBossBattle();
        socket.emit('boss_state_update', { battle: currentBattle });

        console.log(`✅ ${playerName} 已加入世界BOSS战斗`);

      } catch (error) {
        console.error('❌ 加入世界BOSS失败:', error);
        socket.emit('error', { message: '加入世界BOSS失败' });
      }
    });

    /**
     * 攻击世界BOSS
     */
    socket.on('attack_world_boss', async (data) => {
      try {
        const { damage } = data;
        const { playerId, playerName, playerLevel } = socket;

        if (!playerId || !playerName || !damage) {
          console.log(`⚠️ 攻击BOSS参数不完整`);
          return;
        }

        console.log(`⚔️ ${playerName} 攻击BOSS，造成 ${damage} 伤害`);

        // 处理攻击
        const result = await attackBoss(playerId, playerName, playerLevel || 1, damage);

        if (!result.success) {
          socket.emit('error', { message: result.error });
          return;
        }

        // 广播攻击事件给所有玩家
        io.to('world_boss').emit('player_attack_boss', {
          playerId,
          playerName,
          damage,
        });

        // 广播BOSS状态更新
        io.to('world_boss').emit('boss_state_update', {
          battle: result.battle,
        });

        // 如果BOSS被击败
        if (result.bossDefeated) {
          console.log(`🎉 世界BOSS被击败！`);
          
          // 计算每个玩家的奖励
          const battle = result.battle;
          const rewards = {};
          
          // 按伤害排名分配奖励
          const sortedRecords = [...battle.damageRecords].sort((a, b) => b.totalDamage - a.totalDamage);
          
          sortedRecords.forEach((record, index) => {
            const rank = index + 1;
            let multiplier = 1.0;
            
            if (rank === 1) multiplier = 2.0;
            else if (rank === 2) multiplier = 1.5;
            else if (rank === 3) multiplier = 1.3;
            
            const damagePercent = record.totalDamage / battle.boss.maxHealth;
            const contributionBonus = Math.min(damagePercent * 0.5, 0.5);
            
            rewards[record.playerId] = {
              playerId: record.playerId,
              playerName: record.playerName,
              rank,
              exp: Math.floor(battle.boss.rewards.exp * multiplier * (1 + contributionBonus)),
              spiritStones: Math.floor(battle.boss.rewards.spiritStones * multiplier * (1 + contributionBonus)),
              items: generateRandomItems(battle.boss.rewards.items, rank),
            };
          });
          
          // 向每个玩家发送他们的奖励
          sortedRecords.forEach((record) => {
            const playerReward = rewards[record.playerId];
            const playerSocket = Array.from(io.sockets.sockets.values()).find(
              s => s.playerId === record.playerId
            );
            
            if (playerSocket) {
              playerSocket.emit('boss_defeated', {
                rewards: playerReward,
                topDamagers: sortedRecords.slice(0, 10).map(r => ({
                  playerId: r.playerId,
                  playerName: r.playerName,
                  level: r.level,
                  totalDamage: r.totalDamage,
                  hitCount: r.hitCount,
                })),
              });
            }
          });
        }

      } catch (error) {
        console.error('❌ 攻击BOSS失败:', error);
        socket.emit('error', { message: '攻击失败' });
      }
    });

    /**
     * 离开世界BOSS战斗
     */
    socket.on('leave_world_boss', () => {
      try {
        const { playerName } = socket;
        
        if (playerName) {
          socket.leave('world_boss');
          console.log(`👋 ${playerName} 离开世界BOSS战斗`);
        }
      } catch (error) {
        console.error('❌ 离开世界BOSS失败:', error);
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

  // 定期清理统计信息
  setInterval(() => {
    console.log(`📊 Socket.IO 状态 - 在线用户: ${onlineUsers.size}`);
  }, 60000); // 每分钟输出一次

  console.log('✅ Socket.IO 处理器初始化完成');
}

/**
 * 生成随机物品
 */
function generateRandomItems(baseCount, rank) {
  const items = [];
  const itemPool = [
    '神龙之鳞',
    '魔界精华',
    '凤凰羽毛',
    '远古符文',
    '传说装备碎片',
    '高级经验丹',
    '灵石袋',
  ];
  
  let count = baseCount;
  if (rank === 1) count += 3;
  else if (rank === 2) count += 2;
  else if (rank === 3) count += 1;
  
  for (let i = 0; i < count; i++) {
    const randomItem = itemPool[Math.floor(Math.random() * itemPool.length)];
    items.push(randomItem);
  }
  
  return items;
}

module.exports = { initializeSocketHandlers };
