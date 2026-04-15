import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

/// Socket.IO 实时通信服务
/// 处理工会聊天、地图多人等实时功能
class SocketService extends ChangeNotifier {
  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentPlayerId;
  String? _currentPlayerName;
  String? _currentGuildId;
  
  // 回调函数
  Function(Map<String, dynamic>)? onNewGuildMessage;
  Function(Map<String, dynamic>)? onMemberOnline;
  Function(Map<String, dynamic>)? onMemberOffline;
  Function(List<Map<String, dynamic>>)? onOnlineMembers;
  Function(String)? onError;
  
  // 地图相关回调（预留）
  Function(Map<String, dynamic>)? onPlayerJoinedMap;
  Function(Map<String, dynamic>)? onPlayerLeftMap;
  Function(Map<String, dynamic>)? onPlayerMoved;
  Function(Map<String, dynamic>)? onMapPlayers; // 🆕 地图中已有玩家列表
  
  // 世界Boss相关回调
  Function(Map<String, dynamic>)? onBossState;
  Function(Map<String, dynamic>)? onBossDefeated;
  Function(Map<String, dynamic>)? onBossRespawned;
  Function(Map<String, dynamic>)? onBossAttack;
  Function(Map<String, dynamic>)? onBossReward;
  
  bool get isConnected => _isConnected;
  String? get currentGuildId => _currentGuildId;
  
  /// 预连接Socket.IO服务器（启动时调用，用于避免冷启动）
  /// 不带玩家信息，只建立基础连接
  void preconnect(String serverUrl) {
    if (_socket != null) {
      debugPrint('⚠️ Socket已有实例，跳过预连接');
      return;
    }

    debugPrint('🔌 [预连接] 正在连接Socket.IO服务器: $serverUrl');

    try {
      _socket = IO.io(serverUrl, <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,
        'reconnection': true,
        'reconnectionDelay': 1000,
        'reconnectionDelayMax': 5000,
        'reconnectionAttempts': 5,
      });

      _setupEventHandlers();
      _socket!.connect();
      debugPrint('✅ [预连接] Socket.connect() 已调用');
    } catch (e) {
      debugPrint('❌ [预连接] 创建Socket失败: $e');
    }
  }

  /// 连接到Socket.IO服务器（登录后调用，带玩家信息）
  void connect(String serverUrl, String playerId, String playerName) {
    // 如果已经连接且是同一个玩家，跳过
    if (_socket != null && _isConnected && _currentPlayerId == playerId) {
      debugPrint('⚠️ Socket已连接且玩家相同，跳过重复连接');
      return;
    }

    // 如果已有预连接，先断开再重新连接（带上玩家信息）
    if (_socket != null && _isConnected && _currentPlayerId == null) {
      debugPrint('🔄 检测到预连接，正在重新连接带上玩家信息...');
      disconnect();
    }
    
    // 如果有旧连接，先断开
    if (_socket != null) {
      debugPrint('🔄 检测到旧连接，先断开...');
      disconnect();
    }
    
    _currentPlayerId = playerId;
    _currentPlayerName = playerName;
    
    debugPrint('🔌 正在连接Socket.IO服务器: $serverUrl');
    
    try {
      _socket = IO.io(serverUrl, <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,  // 改为 false，手动连接
        'reconnection': true,
        'reconnectionDelay': 1000,
        'reconnectionDelayMax': 5000,
        'reconnectionAttempts': 5,
      });
      
      debugPrint('🔧 Socket实例已创建');
      _setupEventHandlers();
      debugPrint('✅ Socket事件处理器设置完成');
      
      // 手动连接
      debugPrint('🔌 开始手动连接Socket...');
      _socket!.connect();
      debugPrint('✅ Socket.connect() 已调用');
    } catch (e) {
      debugPrint('❌ 创建Socket失败: $e');
      _isConnected = false;
    }
  }
  
  /// 设置事件处理器
  void _setupEventHandlers() {
    if (_socket == null) {
      debugPrint('⚠️ Socket为null，无法设置事件处理器');
      return;
    }
    
    debugPrint('🔧 开始设置Socket事件处理器...');
    
    // 连接中
    _socket!.on('connecting', (_) {
      debugPrint('🔄 Socket.IO正在连接...');
    });
    
    // 连接成功
    _socket!.on('connect', (_) {
      _isConnected = true;
      debugPrint('✅ Socket.IO连接成功: ${_socket!.id}');
      notifyListeners();
    });
    
    // 连接失败
    _socket!.on('connect_error', (error) {
      _isConnected = false;
      debugPrint('❌ Socket.IO连接失败: $error');
      debugPrint('❌ 错误类型: ${error.runtimeType}');
      onError?.call('连接失败，请检查网络');
      notifyListeners();
    });
    
    // 连接超时
    _socket!.on('connect_timeout', (_) {
      _isConnected = false;
      debugPrint('⏱️ Socket.IO连接超时');
      notifyListeners();
    });
    
    // 重新连接尝试
    _socket!.on('reconnect_attempt', (attempt) {
      debugPrint('🔄 Socket.IO重连尝试: $attempt');
    });
    
    // 重新连接失败
    _socket!.on('reconnect_failed', (_) {
      debugPrint('❌ Socket.IO重连失败');
    });
    
    // 断开连接
    _socket!.on('disconnect', (reason) {
      _isConnected = false;
      debugPrint('❌ Socket.IO断开连接，原因: $reason');
      notifyListeners();
    });
    
    // 重连中
    _socket!.on('reconnect_attempt', (attempt) {
      debugPrint('🔄 Socket.IO重连尝试: $attempt');
    });
    
    // 重连成功
    _socket!.on('reconnect', (attempt) {
      _isConnected = true;
      debugPrint('✅ Socket.IO重连成功');
      
      // 重连后重新加入工会聊天室
      if (_currentGuildId != null && _currentPlayerId != null && _currentPlayerName != null) {
        joinGuildChat(_currentGuildId!, _currentPlayerId!, _currentPlayerName!);
      }
      
      notifyListeners();
    });
    
    // 心跳响应
    _socket!.on('pong', (_) {
      // debugPrint('💓 心跳响应');
    });
    
    // ==================== 工会聊天事件 ====================
    
    // 新消息
    _socket!.on('new_guild_message', (data) {
      debugPrint('💬 收到新消息: ${data['playerName']}: ${data['message']}');
      onNewGuildMessage?.call(Map<String, dynamic>.from(data));
    });
    
    // 成员上线
    _socket!.on('member_online', (data) {
      debugPrint('👥 成员上线: ${data['playerName']}');
      onMemberOnline?.call(Map<String, dynamic>.from(data));
    });
    
    // 成员下线
    _socket!.on('member_offline', (data) {
      debugPrint('👋 成员下线: ${data['playerName']}');
      onMemberOffline?.call(Map<String, dynamic>.from(data));
    });
    
    // 在线成员列表
    _socket!.on('online_members', (data) {
      final members = (data['members'] as List)
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
      debugPrint('📋 在线成员: ${members.length}人');
      onOnlineMembers?.call(members);
    });
    
    // ==================== 地图多人事件（预留）====================
    
    // 玩家加入地图
    _socket!.on('player_joined_map', (data) {
      debugPrint('🗺️ 玩家加入地图: ${data['playerName']}');
      onPlayerJoinedMap?.call(Map<String, dynamic>.from(data));
    });
    
    // 玩家离开地图
    _socket!.on('player_left_map', (data) {
      debugPrint('🚪 玩家离开地图: ${data['playerName']}');
      onPlayerLeftMap?.call(Map<String, dynamic>.from(data));
    });
    
    // 玩家移动
    _socket!.on('player_moved', (data) {
      onPlayerMoved?.call(Map<String, dynamic>.from(data));
    });
    
    // 🆕 地图中已有玩家列表
    _socket!.on('map_players', (data) {
      debugPrint('📋 收到地图玩家列表事件');
      onMapPlayers?.call(Map<String, dynamic>.from(data));
    });
    
    // ==================== 世界Boss事件 ====================

    _socket!.on('boss_state', (data) {
      onBossState?.call(Map<String, dynamic>.from(data));
    });

    _socket!.on('boss_defeated', (data) {
      onBossDefeated?.call(Map<String, dynamic>.from(data));
    });

    _socket!.on('boss_respawned', (data) {
      onBossRespawned?.call(Map<String, dynamic>.from(data));
    });

    _socket!.on('boss_attack', (data) {
      onBossAttack?.call(Map<String, dynamic>.from(data));
    });

    _socket!.on('boss_reward', (data) {
      onBossReward?.call(Map<String, dynamic>.from(data));
    });
    
    // 错误消息
    _socket!.on('error', (data) {
      debugPrint('❌ Socket错误: ${data['message']}');
      onError?.call(data['message'] ?? '未知错误');
    });
  }
  
  /// 加入工会聊天室
  void joinGuildChat(String guildId, String playerId, String playerName) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket未连接，无法加入工会聊天');
      return;
    }
    
    _currentGuildId = guildId;
    _currentPlayerId = playerId;
    _currentPlayerName = playerName;
    
    _socket!.emit('join_guild_chat', {
      'guildId': guildId,
      'playerId': playerId,
      'playerName': playerName,
    });
    
    debugPrint('📨 发送加入工会聊天请求: $guildId');
  }
  
  /// 发送工会消息
  void sendGuildMessage(String guildId, String message) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket未连接，无法发送消息');
      onError?.call('未连接到服务器');
      return;
    }
    
    if (message.trim().isEmpty) {
      return;
    }
    
    _socket!.emit('send_guild_message', {
      'guildId': guildId,
      'message': message.trim(),
    });
    
    debugPrint('📨 发送消息: $message');
  }
  
  /// 离开工会聊天室
  void leaveGuildChat(String guildId) {
    if (_socket == null || !_isConnected) {
      return;
    }
    
    _socket!.emit('leave_guild_chat', {
      'guildId': guildId,
    });
    
    _currentGuildId = null;
    debugPrint('👋 离开工会聊天: $guildId');
  }
  
  /// 发送心跳
  void sendPing() {
    if (_socket != null && _isConnected) {
      _socket!.emit('ping');
    }
  }
  
  // ==================== 世界Boss功能 ====================

  /// 加入世界Boss房间
  void joinBossRoom(String playerId, String playerName, int level) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket未连接，无法进入世界Boss房间');
      return;
    }

    _socket!.emit('join_boss_room', {
      'playerId': playerId,
      'playerName': playerName,
      'level': level,
    });

    debugPrint('📨 发送加入世界Boss房间请求: $playerName (等级: $level)');
  }

  /// 离开世界Boss房间
  void leaveBossRoom() {
    if (_socket == null || !_isConnected) {
      return;
    }

    _socket!.emit('leave_boss_room', {});
    debugPrint('👋 离开世界Boss房间');
  }

  /// 攻击世界Boss
  void attackBoss({String skillId = 'basic_attack'}) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket未连接，无法攻击Boss');
      return;
    }

    _socket!.emit('attack_boss', {
      'skillId': skillId,
    });
  }
  
  // ==================== 地图多人功能（预留）====================
  
  /// 加入地图
  void joinMap(String mapId, String playerId, String playerName, Map<String, double> position, int level) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket未连接，无法加入地图');
      return;
    }
    
    _socket!.emit('join_map', {
      'mapId': mapId,
      'playerId': playerId,
      'playerName': playerName,
      'position': position,
      'level': level, // 🆕 包含等级
    });
    
    debugPrint('📨 发送加入地图请求: $mapId, 等级: $level');
  }
  
  /// 发送玩家移动
  void sendPlayerMove(String mapId, String playerId, Map<String, double> position) {
    if (_socket == null || !_isConnected) {
      return;
    }
    
    _socket!.emit('player_move', {
      'mapId': mapId,
      'playerId': playerId,
      'position': position,
    });
  }
  
  /// 离开地图
  void leaveMap(String mapId) {
    if (_socket == null || !_isConnected) {
      return;
    }
    
    _socket!.emit('leave_map', {
      'mapId': mapId,
    });
    
    debugPrint('👋 离开地图: $mapId');
  }
  
  /// 断开连接
  void disconnect() {
    if (_socket != null) {
      debugPrint('🔌 开始断开Socket连接...');
      
      // 先断开连接
      _socket!.disconnect();
      
      // 清除所有事件监听器
      _socket!.clearListeners();
      
      // 不要调用 dispose()，因为 SocketService 是全局的，会被重用
      // _socket!.dispose(); // ❌ 这会导致再次连接失败
      
      // 清空引用
      _socket = null;
      _isConnected = false;
      _currentGuildId = null;
      
      debugPrint('✅ Socket.IO已断开并清理');
      notifyListeners();
    }
  }
  
  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
