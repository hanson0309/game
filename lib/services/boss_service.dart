import 'dart:async';
import 'package:flutter/foundation.dart';
import '../services/socket_service.dart';
import '../providers/game_provider.dart';

class BossParticipant {
  final String playerId;
  final String name;
  final int damage;
  final int rank;

  BossParticipant({
    required this.playerId,
    required this.name,
    required this.damage,
    required this.rank,
  });

  factory BossParticipant.fromJson(Map<String, dynamic> json) {
    return BossParticipant(
      playerId: json['playerId']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      damage: (json['damage'] as num?)?.toInt() ?? 0,
      rank: (json['rank'] as num?)?.toInt() ?? 0,
    );
  }
}

class BossService extends ChangeNotifier {
  bool _isInBossRoom = false;
  bool _isBossAlive = false;
  String _bossId = '';
  String _bossName = '';
  int _bossLevel = 1;
  double _bossHp = 0;
  double _bossMaxHp = 1;
  DateTime? _nextRespawnAt;
  List<BossParticipant> _ranking = [];
  bool _isAutoAttacking = false;
  Timer? _autoAttackTimer;

  bool get isInBossRoom => _isInBossRoom;
  bool get isBossAlive => _isBossAlive;
  String get bossId => _bossId;
  String get bossName => _bossName;
  int get bossLevel => _bossLevel;
  double get bossHp => _bossHp;
  double get bossMaxHp => _bossMaxHp;
  double get bossHpPercent => _bossMaxHp > 0 ? _bossHp / _bossMaxHp : 0;
  DateTime? get nextRespawnAt => _nextRespawnAt;
  List<BossParticipant> get ranking => List.unmodifiable(_ranking);
  bool get isAutoAttacking => _isAutoAttacking;

  void joinBossRoom(SocketService socketService, GameProvider gameProvider) {
    final player = gameProvider.player;
    if (player == null) {
      return;
    }
    socketService.joinBossRoom(player.name, player.name, player.level);
    _isInBossRoom = true;
    notifyListeners();
  }

  void leaveBossRoom(SocketService socketService) {
    socketService.leaveBossRoom();
    _isInBossRoom = false;
    _stopAutoAttack();
    notifyListeners();
  }

  void handleBossState(Map<String, dynamic> data) {
    _bossId = data['bossId']?.toString() ?? '';
    _bossName = data['name']?.toString() ?? '';
    _bossLevel = (data['level'] as num?)?.toInt() ?? 1;
    final currentHp = (data['currentHp'] as num?)?.toDouble() ?? 0;
    final maxHp = (data['maxHp'] as num?)?.toDouble() ?? 1;
    _bossHp = currentHp;
    _bossMaxHp = maxHp <= 0 ? 1 : maxHp;
    final status = data['status']?.toString();
    _isBossAlive = status == null || status == 'alive';
    if (data['nextRespawnAt'] != null) {
      final ts = data['nextRespawnAt'];
      if (ts is int) {
        _nextRespawnAt = DateTime.fromMillisecondsSinceEpoch(ts);
      } else if (ts is String) {
        _nextRespawnAt = DateTime.tryParse(ts);
      }
    } else {
      _nextRespawnAt = null;
    }
    final list = data['ranking'];
    if (list is List) {
      _ranking = list
          .map((e) => BossParticipant.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } else {
      _ranking = [];
    }
    notifyListeners();
  }

  void handleBossDefeated(Map<String, dynamic> data) {
    handleBossState(data);
    _isBossAlive = false;
    notifyListeners();
  }

  void handleBossRespawned(Map<String, dynamic> data) {
    _bossId = data['bossId']?.toString() ?? _bossId;
    _bossName = data['name']?.toString() ?? _bossName;
    _bossLevel = (data['level'] as num?)?.toInt() ?? _bossLevel;
    final currentHp = (data['currentHp'] as num?)?.toDouble() ?? _bossMaxHp;
    final maxHp = (data['maxHp'] as num?)?.toDouble() ?? _bossMaxHp;
    _bossHp = currentHp;
    _bossMaxHp = maxHp <= 0 ? 1 : maxHp;
    _isBossAlive = true;
    _nextRespawnAt = null;
    _ranking = [];
    notifyListeners();
  }

  /// 处理Boss攻击事件
  void handleBossAttack(Map<String, dynamic> data, GameProvider gameProvider) {
    final player = gameProvider.player;
    if (player == null) {
      return;
    }

    if (!_isInBossRoom) {
      return;
    }

    // 如果玩家当前未开启自动攻击，则视为未参与战斗，忽略Boss攻击
    if (!_isAutoAttacking) {
      return;
    }

    final myId = player.name;
    final targets = data['targets'];
    if (targets is List) {
      for (final t in targets) {
        if (t is Map) {
          final targetId = t['playerId']?.toString();
          if (targetId == myId) {
            final damage = (t['damage'] as num?)?.toDouble() ?? 0;
            if (damage > 0) {
              gameProvider.playerTakeDamage(damage);
            }
          }
        }
      }
    }
  }

  /// 处理Boss奖励事件
  void handleBossReward(Map<String, dynamic> data, GameProvider gameProvider) {
    final player = gameProvider.player;
    if (player == null) {
      return;
    }

    final myId = player.name;
    final rewardPlayerId = data['playerId']?.toString();
    if (rewardPlayerId != null && rewardPlayerId != myId) {
      return;
    }

    final rewards = data['rewards'];
    if (rewards is Map) {
      final spiritStones = (rewards['spiritStones'] as num?)?.toInt() ?? 0;
      final exp = (rewards['exp'] as num?)?.toInt() ?? 0;

      if (spiritStones > 0) {
        player.spiritStones += spiritStones;
      }
      if (exp > 0) {
        player.addExp(exp);
      }

      // 持久化并尝试同步到云端
      gameProvider.saveGameData();
      gameProvider.syncPlayerDataToCloud();
    }
  }

  void sendAttack(SocketService socketService) {
    if (!_isBossAlive) {
      return;
    }
    socketService.attackBoss();
  }

  void toggleAutoAttack(SocketService socketService) {
    final target = !_isAutoAttacking;
    _isAutoAttacking = target;
    if (target) {
      _startAutoAttack(socketService);
    } else {
      _stopAutoAttack();
    }
    notifyListeners();
  }

  void _startAutoAttack(SocketService socketService) {
    _autoAttackTimer?.cancel();
    _autoAttackTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!_isBossAlive || !_isInBossRoom) {
        timer.cancel();
        return;
      }
      socketService.attackBoss();
    });
  }

  void _stopAutoAttack() {
    _autoAttackTimer?.cancel();
    _autoAttackTimer = null;
    _isAutoAttacking = false;
  }

  void reset() {
    _isInBossRoom = false;
    _bossId = '';
    _bossName = '';
    _bossLevel = 1;
    _bossHp = 0;
    _bossMaxHp = 1;
    _ranking = [];
    _nextRespawnAt = null;
    _stopAutoAttack();
    notifyListeners();
  }

  @override
  void dispose() {
    _autoAttackTimer?.cancel();
    super.dispose();
  }
}
