import 'package:flutter/foundation.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;

/// Socket.IO real-time communication service
/// Handles guild chat, multiplayer maps, and other real-time features
class SocketService extends ChangeNotifier {
  IO.Socket? _socket;
  bool _isConnected = false;
  String? _currentPlayerId;
  String? _currentPlayerName;
  String? _currentGuildId;

  // Callback functions
  Function(Map<String, dynamic>)? onNewGuildMessage;
  Function(Map<String, dynamic>)? onMemberOnline;
  Function(Map<String, dynamic>)? onMemberOffline;
  Function(List<Map<String, dynamic>>)? onOnlineMembers;
  Function(String)? onError;

  // Map-related callbacks (reserved)
  Function(Map<String, dynamic>)? onPlayerJoinedMap;
  Function(Map<String, dynamic>)? onPlayerLeftMap;
  Function(Map<String, dynamic>)? onPlayerMoved;
  Function(Map<String, dynamic>)? onMapPlayers; // 🆕 List of players already in map

  // World Boss related callbacks
  Function(Map<String, dynamic>)? onBossState;
  Function(Map<String, dynamic>)? onBossDefeated;
  Function(Map<String, dynamic>)? onBossRespawned;
  Function(Map<String, dynamic>)? onBossAttack;
  Function(Map<String, dynamic>)? onBossReward;
  
  bool get isConnected => _isConnected;
  String? get currentGuildId => _currentGuildId;
  
  /// Pre-connect to Socket.IO server (called at startup to avoid cold start)
  /// No player info, only establishes basic connection
  void preconnect(String serverUrl) {
    if (_socket != null) {
      debugPrint('⚠️ Socket instance already exists, skipping pre-connection');
      return;
    }

    debugPrint('🔌 [Pre-connect] Connecting to Socket.IO server: $serverUrl');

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
      debugPrint('✅ [Pre-connect] Socket.connect() called');
    } catch (e) {
      debugPrint('❌ [Pre-connect] Failed to create socket: $e');
    }
  }

  /// Connect to Socket.IO server (called after login with player info)
  void connect(String serverUrl, String playerId, String playerName) {
    // If already connected and same player, skip
    if (_socket != null && _isConnected && _currentPlayerId == playerId) {
      debugPrint('⚠️ Socket already connected with same player, skipping duplicate connection');
      return;
    }

    // If pre-connected, disconnect and reconnect with player info
    if (_socket != null && _isConnected && _currentPlayerId == null) {
      debugPrint('🔄 Pre-connection detected, reconnecting with player info...');
      disconnect();
    }

    // If old connection exists, disconnect first
    if (_socket != null) {
      debugPrint('🔄 Old connection detected, disconnecting first...');
      disconnect();
    }

    _currentPlayerId = playerId;
    _currentPlayerName = playerName;

    debugPrint('🔌 Connecting to Socket.IO server: $serverUrl');

    try {
      _socket = IO.io(serverUrl, <String, dynamic>{
        'transports': ['websocket'],
        'autoConnect': false,  // Changed to false, manual connect
        'reconnection': true,
        'reconnectionDelay': 1000,
        'reconnectionDelayMax': 5000,
        'reconnectionAttempts': 5,
      });

      debugPrint('🔧 Socket instance created');
      _setupEventHandlers();
      debugPrint('✅ Socket event handlers setup complete');

      // Manual connect
      debugPrint('🔌 Starting manual socket connection...');
      _socket!.connect();
      debugPrint('✅ Socket.connect() called');
    } catch (e) {
      debugPrint('❌ Failed to create socket: $e');
      _isConnected = false;
    }
  }
  
  /// Setup event handlers
  void _setupEventHandlers() {
    if (_socket == null) {
      debugPrint('⚠️ Socket is null, cannot setup event handlers');
      return;
    }

    debugPrint('🔧 Starting to setup socket event handlers...');

    // Connecting
    _socket!.on('connecting', (_) {
      debugPrint('🔄 Socket.IO connecting...');
    });

    // Connected
    _socket!.on('connect', (_) {
      _isConnected = true;
      debugPrint('✅ Socket.IO connected: ${_socket!.id}');
      notifyListeners();
    });

    // Connection error
    _socket!.on('connect_error', (error) {
      _isConnected = false;
      debugPrint('❌ Socket.IO connection failed: $error');
      debugPrint('❌ Error type: ${error.runtimeType}');
      onError?.call('Connection failed, please check network');
      notifyListeners();
    });

    // Connection timeout
    _socket!.on('connect_timeout', (_) {
      _isConnected = false;
      debugPrint('⏱️ Socket.IO connection timeout');
      notifyListeners();
    });

    // Reconnection attempt
    _socket!.on('reconnect_attempt', (attempt) {
      debugPrint('🔄 Socket.IO reconnection attempt: $attempt');
    });

    // Reconnection failed
    _socket!.on('reconnect_failed', (_) {
      debugPrint('❌ Socket.IO reconnection failed');
    });

    // Disconnected
    _socket!.on('disconnect', (reason) {
      _isConnected = false;
      debugPrint('❌ Socket.IO disconnected, reason: $reason');
      notifyListeners();
    });

    // Reconnecting
    _socket!.on('reconnect_attempt', (attempt) {
      debugPrint('🔄 Socket.IO reconnection attempt: $attempt');
    });

    // Reconnected
    _socket!.on('reconnect', (attempt) {
      _isConnected = true;
      debugPrint('✅ Socket.IO reconnected');

      // Rejoin guild chat room after reconnection
      if (_currentGuildId != null && _currentPlayerId != null && _currentPlayerName != null) {
        joinGuildChat(_currentGuildId!, _currentPlayerId!, _currentPlayerName!);
      }

      notifyListeners();
    });

    // Heartbeat response
    _socket!.on('pong', (_) {
      // debugPrint('💓 Heartbeat response');
    });

    // ==================== Guild Chat Events ====================

    // New message
    _socket!.on('new_guild_message', (data) {
      debugPrint('💬 Received new message: ${data['playerName']}: ${data['message']}');
      onNewGuildMessage?.call(Map<String, dynamic>.from(data));
    });

    // Member online
    _socket!.on('member_online', (data) {
      debugPrint('👥 Member online: ${data['playerName']}');
      onMemberOnline?.call(Map<String, dynamic>.from(data));
    });

    // Member offline
    _socket!.on('member_offline', (data) {
      debugPrint('👋 Member offline: ${data['playerName']}');
      onMemberOffline?.call(Map<String, dynamic>.from(data));
    });

    // Online members list
    _socket!.on('online_members', (data) {
      final members = (data['members'] as List)
          .map((m) => Map<String, dynamic>.from(m))
          .toList();
      debugPrint('📋 Online members: ${members.length} people');
      onOnlineMembers?.call(members);
    });

    // ==================== Multiplayer Map Events (Reserved) ====================

    // Player joined map
    _socket!.on('player_joined_map', (data) {
      debugPrint('🗺️ Player joined map: ${data['playerName']}');
      onPlayerJoinedMap?.call(Map<String, dynamic>.from(data));
    });

    // Player left map
    _socket!.on('player_left_map', (data) {
      debugPrint('🚪 Player left map: ${data['playerName']}');
      onPlayerLeftMap?.call(Map<String, dynamic>.from(data));
    });

    // Player moved
    _socket!.on('player_moved', (data) {
      onPlayerMoved?.call(Map<String, dynamic>.from(data));
    });

    // 🆕 Map players list
    _socket!.on('map_players', (data) {
      debugPrint('📋 Received map players list event');
      onMapPlayers?.call(Map<String, dynamic>.from(data));
    });

    // ==================== World Boss Events ====================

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

    // Error message
    _socket!.on('error', (data) {
      debugPrint('❌ Socket error: ${data['message']}');
      onError?.call(data['message'] ?? 'Unknown error');
    });
  }
  
  /// Join guild chat room
  void joinGuildChat(String guildId, String playerId, String playerName) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket not connected, cannot join guild chat');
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

    debugPrint('📨 Sent join guild chat request: $guildId');
  }

  /// Send guild message
  void sendGuildMessage(String guildId, String message) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket not connected, cannot send message');
      onError?.call('Not connected to server');
      return;
    }

    if (message.trim().isEmpty) {
      return;
    }

    _socket!.emit('send_guild_message', {
      'guildId': guildId,
      'message': message.trim(),
    });

    debugPrint('📨 Sent message: $message');
  }

  /// Broadcast a message that has already been persisted through HTTP.
  void broadcastGuildMessage(String guildId, Map<String, dynamic> messageData) {
    if (_socket == null || !_isConnected) {
      return;
    }

    _socket!.emit('broadcast_guild_message', {
      'guildId': guildId,
      'messageData': messageData,
    });

    debugPrint('📨 Broadcast saved guild message: ${messageData['messageId']}');
  }

  /// Leave guild chat room
  void leaveGuildChat(String guildId) {
    if (_socket == null || !_isConnected) {
      return;
    }

    _socket!.emit('leave_guild_chat', {
      'guildId': guildId,
    });

    _currentGuildId = null;
    debugPrint('👋 Left guild chat: $guildId');
  }

  /// Send heartbeat
  void sendPing() {
    if (_socket != null && _isConnected) {
      _socket!.emit('ping');
    }
  }

  // ==================== World Boss Features ====================

  /// Join world boss room
  void joinBossRoom(String playerId, String playerName, int level) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket not connected, cannot enter world boss room');
      return;
    }

    _socket!.emit('join_boss_room', {
      'playerId': playerId,
      'playerName': playerName,
      'level': level,
    });

    debugPrint('📨 Sent join world boss room request: $playerName (level: $level)');
  }

  /// Leave world boss room
  void leaveBossRoom() {
    if (_socket == null || !_isConnected) {
      return;
    }

    _socket!.emit('leave_boss_room', {});
    debugPrint('👋 Left world boss room');
  }

  /// Attack world boss
  void attackBoss({String skillId = 'basic_attack'}) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket not connected, cannot attack boss');
      return;
    }

    _socket!.emit('attack_boss', {
      'skillId': skillId,
    });
  }

  // ==================== Multiplayer Map Features (Reserved) ====================

  /// Join map
  void joinMap(String mapId, String playerId, String playerName, Map<String, double> position, int level) {
    if (_socket == null || !_isConnected) {
      debugPrint('⚠️ Socket not connected, cannot join map');
      return;
    }

    _socket!.emit('join_map', {
      'mapId': mapId,
      'playerId': playerId,
      'playerName': playerName,
      'position': position,
      'level': level, // 🆕 Include level
    });

    debugPrint('📨 Sent join map request: $mapId, level: $level');
  }

  /// Send player movement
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

  /// Leave map
  void leaveMap(String mapId) {
    if (_socket == null || !_isConnected) {
      return;
    }

    _socket!.emit('leave_map', {
      'mapId': mapId,
    });

    debugPrint('👋 Left map: $mapId');
  }

  /// Disconnect
  void disconnect() {
    if (_socket != null) {
      debugPrint('🔌 Starting to disconnect socket...');

      // Disconnect first
      _socket!.disconnect();

      // Clear all event listeners
      _socket!.clearListeners();

      // Don't call dispose() because SocketService is global and will be reused
      // _socket!.dispose(); // ❌ This will cause reconnection to fail

      // Clear references
      _socket = null;
      _isConnected = false;
      _currentGuildId = null;

      debugPrint('✅ Socket.IO disconnected and cleaned up');
      notifyListeners();
    }
  }
  
  @override
  void dispose() {
    disconnect();
    super.dispose();
  }
}
