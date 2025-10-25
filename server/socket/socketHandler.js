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
          playerName,
          guildId,
          mapId: null,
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
        const { mapId, playerId, playerName, position } = data;
        
        if (!mapId || !playerId || !playerName) {
          socket.emit('error', { message: '缺少必要参数' });
          return;
        }

        // 加入地图房间
        socket.join(`map_${mapId}`);
        
        // 保存信息
        socket.mapId = mapId;
        socket.playerId = playerId;
        socket.playerName = playerName;
        socket.position = position || { x: 0, y: 0 };

        // 更新在线用户
        const user = onlineUsers.get(playerId);
        if (user) {
          user.mapId = mapId;
        }

        console.log(`🗺️ ${playerName} 进入地图: ${mapId}`);

        // 通知其他玩家
        socket.to(`map_${mapId}`).emit('player_joined_map', {
          playerId,
          playerName,
          position: socket.position,
        });

        // 获取地图中的其他玩家
        const mapPlayers = Array.from(onlineUsers.values())
          .filter(user => user.mapId === mapId && user.playerId !== playerId)
          .map(user => ({
            playerId: user.playerId,
            playerName: user.playerName,
          }));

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
        const { playerId } = socket;

        if (!mapId || !position || !playerId) return;

        socket.position = position;

        // 广播给地图中的其他玩家
        socket.to(`map_${mapId}`).emit('player_moved', {
          playerId,
          position,
        });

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

module.exports = { initializeSocketHandlers };
