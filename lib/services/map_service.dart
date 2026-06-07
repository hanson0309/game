import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/map_area.dart';
import '../models/enemy.dart';
import '../models/position.dart';
import '../models/player.dart';
import '../models/skill.dart';
import '../models/equipment_item.dart';
import '../models/online_player.dart';
import '../utils/game_icons.dart';
import 'socket_service.dart';

class LootDrop {
  final String id;
  final Position position;
  final String type; // 'spirit_stone', 'exp_pill', 'equipment'
  final int? amount; // Spirit stones or experience pill quantity
  final EquipmentItem? equipment; // Equipment
  final DateTime createdAt;
  bool isBeingCollected; // Whether being collected (playing fly-to-player animation)

  LootDrop({
    required this.id,
    required this.position,
    required this.type,
    this.amount,
    this.equipment,
    this.isBeingCollected = false,
  }) : createdAt = DateTime.now();
}

class AttackEffect {
  final String id;
  final Position start;
  final Position target;
  final DateTime createdAt;
  final bool isPlayerAttack; // true = player attack, false = enemy attack

  AttackEffect({
    required this.id,
    required this.start,
    required this.target,
    this.isPlayerAttack = true,
  }) : createdAt = DateTime.now();
}

class DeathEffectData {
  final String id;
  final Position position;
  final DateTime createdAt;

  DeathEffectData({
    required this.id,
    required this.position,
  }) : createdAt = DateTime.now();
}

class SkillEffectData {
  final String id;
  final String skillId;
  final Position position;
  final Position? target;
  final DateTime createdAt;

  SkillEffectData({
    required this.id,
    required this.skillId,
    required this.position,
    this.target,
  }) : createdAt = DateTime.now();
}

class MapEnemy {
  final String id;
  final Enemy template;
  Position position;
  Position? targetPosition;
  double patrolTimer;
  bool isDead;
  double currentHealth;
  final double maxHealth;
  final double attack;
  final double defense;
  bool isAttacking; // Whether attacking
  bool isHurt; // Whether hurt
  DateTime? lastAnimationChange; // Last animation state change time

  MapEnemy({
    required this.id,
    required this.template,
    required this.position,
    this.targetPosition,
    this.patrolTimer = 0,
    this.isDead = false,
    double? currentHealth,
    double? maxHealth,
    double? attack,
    double? defense,
    this.isAttacking = false,
    this.isHurt = false,
    this.lastAnimationChange,
  })  : maxHealth = maxHealth ?? template.baseHealth,
        attack = attack ?? template.baseAttack,
        defense = defense ?? template.baseDefense,
        currentHealth = currentHealth ?? (maxHealth ?? template.baseHealth);
}

class ActiveBuff {
  final String skillId;
  final Map<String, double> effects;
  final DateTime startTime;
  final int duration; // seconds

  ActiveBuff({
    required this.skillId,
    required this.effects,
    required this.startTime,
    required this.duration,
  });

  bool get isExpired {
    return DateTime.now().difference(startTime).inSeconds >= duration;
  }

  int get remainingSeconds {
    final elapsed = DateTime.now().difference(startTime).inSeconds;
    return (duration - elapsed).clamp(0, duration);
  }
}

class MapService extends ChangeNotifier {
  // Distance constants (pixel units)
  static const double playerRadius = 35.0; // Player collision radius
  static const double enemyRadius = 30.0; // Enemy collision radius
  static const double healthBarOffset = 63.0;

  // Combat distance design
  static const double playerAttackRange = 90.0; // Player attack range (closer)
  static const double playerAttackRangeSq = playerAttackRange * playerAttackRange; // 8100

  static const double enemyDetectionRange = 250.0; // Enemy detection range
  static const double enemyDetectionRangeSq = enemyDetectionRange * enemyDetectionRange; // 62500

  static const double enemyAttackRange = 90.0; // Enemy attack range (closer, same as player)
  static const double enemyAttackRangeSq = enemyAttackRange * enemyAttackRange; // 8100

  static const double enemyIdealDistance = 80.0; // Enemy ideal distance
  static const double enemyIdealDistanceSq = enemyIdealDistance * enemyIdealDistance; // 6400

  static const double enemyMinDistance = 60.0; // Enemy minimum distance (retreat if too close)
  static const double enemyMinDistanceSq = enemyMinDistance * enemyMinDistance; // 10000

  static const double enemyMaxDistance = 170.0; // Enemy maximum distance (approach if too far)
  static const double enemyMaxDistanceSq = enemyMaxDistance * enemyMaxDistance; // 28900

  static const double lootPickupRange = 200.0;
  static const double lootPickupRangeSq = lootPickupRange * lootPickupRange; // 40000

  // AI behavior parameters
  static const double enemyMoveSpeed = 100.0; // Enemy movement speed (pixels/second)
  static const double enemyPatrolSpeed = 60.0; // Enemy patrol speed
  static const double enemyChaseSpeed = 120.0; // Enemy chase speed
  static const double enemyRetreatSpeed = 110.0; // Enemy retreat speed

  MapArea? _currentArea;
  Position _playerPosition = Position(x: 400, y: 300);
  final List<MapEnemy> _enemies = [];
  final List<AttackEffect> _attackEffects = [];
  final List<DeathEffectData> _deathEffects = [];
  final List<SkillEffectData> _skillEffects = [];
  final List<LootDrop> _lootDrops = [];
  final Map<String, SkillCooldown> _skillCooldowns = {};
  final List<ActiveBuff> _activeBuffs = [];
  Timer? _updateTimer;
  Timer? _spawnTimer;
  final Random _random = Random();
  Position? _patrolTarget;
  bool _encounterEffectActive = false;
  String? _inCombatWithEnemyId;
  bool _playerShaking = false;
  Player? _player;
  DateTime _lastUpdate = DateTime.now();
  DateTime _lastPlayerAttack = DateTime.fromMillisecondsSinceEpoch(0);
  final Map<String, DateTime> _lastEnemyAttack = {}; // Last attack time for each enemy
  bool _manualMove = false;
  DateTime _lastManualMoveTime = DateTime.now();
  bool _playerDead = false;
  int _respawnCountdown = 0;
  Timer? _respawnTimer;
  bool _stateChanged = false; // Flag whether state has changed

  // Online multiplayer
  final Map<String, OnlinePlayer> _onlinePlayers = {};
  SocketService? _socketService;
  Timer? _positionSyncTimer;
  String? _onlineMapId;
  String? _playerId;
  String? _playerName;

  // Player animation state
  bool _isPlayerMoving = false;
  bool _isPlayerAttacking = false;
  DateTime? _playerAttackAnimStart;
  bool _isPlayerHurt = false;
  DateTime? _playerHurtAnimStart;

  // Loot pickup callbacks
  Function(String itemName, int amount)? onItemPickup;
  Function(EquipmentItem equipment)? onEquipmentPickup;
  Function(String materialId, int amount)? onMaterialPickup;

  MapService();

  MapArea? get currentArea => _currentArea;
  Position get playerPosition => _playerPosition;
  List<MapEnemy> get enemies => _enemies.where((e) => !e.isDead).toList();
  List<OnlinePlayer> get onlinePlayers => _onlinePlayers.values.toList();
  List<AttackEffect> get attackEffects => _attackEffects;
  List<DeathEffectData> get deathEffects => _deathEffects;
  List<SkillEffectData> get skillEffects => _skillEffects;
  List<LootDrop> get lootDrops => _lootDrops;
  bool get encounterEffectActive => _encounterEffectActive;
  bool get playerShaking => _playerShaking;
  String? get inCombatWithEnemyId => _inCombatWithEnemyId;
  bool get playerDead => _playerDead;
  int get respawnCountdown => _respawnCountdown;
  bool get isPlayerMoving => _isPlayerMoving;
  bool get isPlayerAttacking => _isPlayerAttacking;
  bool get isPlayerHurt => _isPlayerHurt;

  void setPlayer(Player player) {
    _player = player;
  }

  void setPlayerInfo(String playerId, String playerName) {
    _playerId = playerId;
    _playerName = playerName;

    if (_currentArea != null) {
      _joinMapOnline();
    }
  }

  void setSocketService(SocketService socketService) {
    if (_socketService == socketService) {
      _setupSocketListeners();
      if (_currentArea != null && _playerId != null && _playerName != null) {
        _joinMapOnline();
      }
      return;
    }

    _socketService?.removeListener(_handleSocketStatusChanged);
    _socketService = socketService;
    _socketService!.addListener(_handleSocketStatusChanged);
    _setupSocketListeners();

    // If already in a map, join it online
    if (_currentArea != null && _playerId != null && _playerName != null) {
      debugPrint('🔄 Socket service connected, joining current map online');
      _joinMapOnline();
    }
  }

  void _handleSocketStatusChanged() {
    if (_socketService?.isConnected ?? false) {
      _joinMapOnline();
      return;
    }

    _positionSyncTimer?.cancel();
    _positionSyncTimer = null;
    _onlineMapId = null;
  }

  void _setupSocketListeners() {
    if (_socketService == null) return;

    // Listen for other players joining the map
    _socketService!.onPlayerJoinedMap = (data) {
      final playerId = data['playerId'] as String;
      if (playerId == _playerId) return; // Ignore self

      final player = OnlinePlayer.fromJson(data);
      _onlinePlayers[playerId] = player;
      debugPrint('🗺️ Player joined map: ${player.playerName}');
      notifyListeners();
    };

    // Listen for other players leaving the map
    _socketService!.onPlayerLeftMap = (data) {
      final playerId = data['playerId'] as String;
      _onlinePlayers.remove(playerId);
      debugPrint('🚪 Player left map: $playerId');
      notifyListeners();
    };

    // Listen for other players moving
    _socketService!.onPlayerMoved = (data) {
      final playerId = data['playerId'] as String;
      if (playerId == _playerId) return; // Ignore self

      final existingPlayer = _onlinePlayers[playerId];
      if (existingPlayer != null) {
        final position = data['position'] as Map<String, dynamic>;
        final newX = (position['x'] as num).toDouble();
        final newY = (position['y'] as num).toDouble();

        // Use interpolation for smooth movement
        existingPlayer.updateTargetPosition(newX, newY);
        notifyListeners();
      } else {
        final player = OnlinePlayer.fromJson(data);
        _onlinePlayers[playerId] = player;
        notifyListeners();
      }
    };

    // Listen for existing players in the map
    _socketService!.onMapPlayers = (data) {
      final players = data['players'] as List;
      _onlinePlayers.clear();
      for (var playerData in players) {
        final playerId = playerData['playerId'] as String;
        if (playerId == _playerId) continue; // Ignore self

        final player = OnlinePlayer.fromJson(playerData as Map<String, dynamic>);
        _onlinePlayers[playerId] = player;
      }
      debugPrint('📋 Loaded ${_onlinePlayers.length} online players in map');
      notifyListeners();
    };
  }

  void _joinMapOnline() {
    debugPrint('🔍 _joinMapOnline called: socketService=$_socketService, playerId=$_playerId, playerName=$_playerName, currentArea=$_currentArea');

    if (_socketService == null || _playerId == null || _playerName == null || _currentArea == null) {
      debugPrint('⚠️ Cannot join map online - missing required data');
      return;
    }

    if (!_socketService!.isConnected) {
      debugPrint('⚠️ Cannot join map online - socket not connected');
      return;
    }

    if (_onlineMapId == _currentArea!.id && (_positionSyncTimer?.isActive ?? false)) {
      _syncPlayerPosition();
      return;
    }

    debugPrint('📨 Sending join map request: ${_currentArea!.id}, playerId: $_playerId, playerName: $_playerName, level: ${_player?.level ?? 1}');

    _socketService!.joinMap(
      _currentArea!.id,
      _playerId!,
      _playerName!,
      {
        'x': _playerPosition.x,
        'y': _playerPosition.y,
      },
      _player?.level ?? 1,
    );

    _onlineMapId = _currentArea!.id;

    // Start syncing position every 500ms
    _positionSyncTimer?.cancel();
    _positionSyncTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      _syncPlayerPosition();
    });
    _syncPlayerPosition();
  }

  void _syncPlayerPosition() {
    if (_socketService == null || _playerId == null || _currentArea == null) return;
    if (!_socketService!.isConnected) return;

    _socketService!.sendPlayerMove(
      _currentArea!.id,
      _playerId!,
      {
        'x': _playerPosition.x,
        'y': _playerPosition.y,
      },
    );
  }

  void _leaveMapOnline() {
    final mapId = _onlineMapId ?? _currentArea?.id;

    if (_socketService != null && _socketService!.isConnected && mapId != null) {
      _socketService!.leaveMap(mapId);
    }

    _positionSyncTimer?.cancel();
    _positionSyncTimer = null;
    _onlineMapId = null;
    _onlinePlayers.clear();
  }

  void _updateOnlinePlayers(double dt) {
    bool anyMoving = false;
    for (var player in _onlinePlayers.values) {
      if (player.isMoving) {
        player.interpolatePosition(dt);
        anyMoving = true;
      }
    }
    if (anyMoving) {
      _stateChanged = true;
    }
  }

  void enterArea(String areaId) {
    final area = MapArea.getAreaById(areaId);
    if (area == null) return;

    if (kDebugMode) {
      print('[MapService] ========== Entering area: ${area.name} ==========');
    }

    // Leave previous map online
    if (_currentArea != null) {
      _leaveMapOnline();
    }

    _currentArea = area;
    _playerPosition = Position(x: area.width / 2, y: area.height / 2);
    _enemies.clear();
    _spawnInitialEnemies();
    _startTimers();

    // Join new map online
    _joinMapOnline();

    if (kDebugMode) {
      print('[MapService] Area initialization complete - Enemy count: ${_enemies.length}');
    }
    notifyListeners();
  }

  void exitArea() {
    if (kDebugMode) {
      print('[MapService] Exiting area');
    }
    _leaveMapOnline();
    _stopTimers();
    _currentArea = null;
    _enemies.clear();
    _patrolTarget = null;
    notifyListeners();
  }

  void movePlayer(double dx, double dy, {bool manual = false}) {
    if (_currentArea == null) return;

    _manualMove = manual;
    if (manual) {
      _lastManualMoveTime = DateTime.now();
    }

    // Check if moving (but not counted as moving when attacking or hurt)
    if (!_isPlayerAttacking && !_isPlayerHurt) {
      _isPlayerMoving = (dx.abs() > 0.1 || dy.abs() > 0.1);
    } else {
      // Force stop movement animation when attacking or hurt
      _isPlayerMoving = false;
    }

    // Use constants
    final minX = playerRadius;
    final minY = playerRadius;
    final maxX = _currentArea!.width - playerRadius;
    final maxY = _currentArea!.height - healthBarOffset;

    final newX = (_playerPosition.x + dx).clamp(minX, maxX);
    final newY = (_playerPosition.y + dy).clamp(minY, maxY);
    _playerPosition = Position(x: newX, y: newY);

    _checkEnemyCollision();
    notifyListeners();
  }

  void togglePatrolMode() {
    // Manual patrol toggle removed, now auto-patrols
  }

  void _startTimers() {
    _updateTimer?.cancel();
    _spawnTimer?.cancel();

    if (kDebugMode) {
      print('[MapService] Starting timers - Spawn interval: ${_currentArea!.spawnInterval}s, Max enemies: ${_currentArea!.maxEnemies}');
    }

    _updateTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      final now = DateTime.now();
      final dt = now.difference(_lastUpdate).inMilliseconds / 1000.0;
      _lastUpdate = now;

      _stateChanged = false; // Reset state flag

      _updateEnemies(dt);
      _updatePatrol();
      _updateCombat(dt);
      _updateEnemyAttacks(dt);
      _checkLootPickup();
      _updateOnlinePlayers(dt); // Update online player positions with interpolation

      // Only notify UI when state actually changes
      if (_stateChanged) {
        notifyListeners();
      }
    });

    _spawnTimer = Timer.periodic(
      Duration(seconds: _currentArea!.spawnInterval.toInt()),
      (_) {
        _spawnEnemy();
      },
    );
  }

  void _stopTimers() {
    if (kDebugMode) {
      print('[MapService] Stopping timers');
    }
    _updateTimer?.cancel();
    _spawnTimer?.cancel();
    _updateTimer = null;
    _spawnTimer = null;
  }

  void _spawnInitialEnemies() {
    if (_currentArea == null) return;

    final initialCount = (_currentArea!.maxEnemies * 0.5).toInt();
    for (int i = 0; i < initialCount; i++) {
      _spawnEnemy();
    }
  }

  void _spawnEnemy() {
    if (_currentArea == null) {
      return;
    }

    if (_enemies.length >= _currentArea!.maxEnemies) {
      return;
    }

    final enemyId = _selectRandomEnemy();
    if (enemyId == null) {
      return;
    }

    final template = Enemy.getEnemyById(enemyId);
    if (template == null) {
      return;
    }

    // Scale enemy by player realm multiplier to prevent high realm one-shots
    final playerAtkMult = _player?.currentRealm.attributeMultipliers['attack'] ?? 1.0;
    final healthScale = (playerAtkMult * 0.5 + 1.0).clamp(1.0, 500.0);
    final statScale = (playerAtkMult * 0.1 + 1.0).clamp(1.0, 100.0);
    final scaledMaxHealth = template.baseHealth * healthScale;
    final scaledAttack = template.baseAttack * statScale;
    final scaledDefense = template.baseDefense * statScale;

    final position = _getRandomSpawnPosition();
    final enemy = MapEnemy(
      id: '${enemyId}_${DateTime.now().millisecondsSinceEpoch}',
      template: template,
      position: position,
      maxHealth: scaledMaxHealth,
      attack: scaledAttack,
      defense: scaledDefense,
      currentHealth: scaledMaxHealth,
    );

    _enemies.add(enemy);
    notifyListeners();
  }

  String? _selectRandomEnemy() {
    if (_currentArea == null) return null;

    final rand = _random.nextDouble();
    double cumulative = 0;

    for (final entry in _currentArea!.spawnRates.entries) {
      cumulative += entry.value;
      if (rand <= cumulative) {
        return entry.key;
      }
    }

    return _currentArea!.enemyTypes.isNotEmpty ? _currentArea!.enemyTypes.first : null;
  }

  Position _getRandomSpawnPosition() {
    if (_currentArea == null) {
      return Position(x: 400, y: 300);
    }

    final minDistance = 400.0; // Increase minimum spawn distance to avoid immediate encounters
    Position position;
    int attempts = 0;

    do {
      position = Position(
        x: enemyRadius + _random.nextDouble() * (_currentArea!.width - 2 * enemyRadius),
        y: enemyRadius + _random.nextDouble() * (_currentArea!.height - 2 * enemyRadius),
      );
      attempts++;
    } while (position.distanceTo(_playerPosition) < minDistance * minDistance && attempts < 10);

    return position;
  }

  void _updateEnemies(double dt) {
    if (_currentArea == null) return;

    bool enemyMoved = false;
    for (final enemy in _enemies) {
      if (enemy.isDead) continue;

      final distanceSqToPlayer = enemy.position.distanceTo(_playerPosition);
      final actualDistance = sqrt(distanceSqToPlayer);

      // Enemy AI state machine
      if (actualDistance <= enemyDetectionRange) {
        // Within detection range - combat mode
        if (actualDistance < enemyMinDistance) {
          // Too close, retreat to maintain distance
          _moveEnemyAway(enemy, _playerPosition, dt);
          enemyMoved = true;
        } else if (actualDistance > enemyMaxDistance) {
          // Too far, chase closer
          _moveEnemyTowards(enemy, _playerPosition, dt, enemyChaseSpeed);
          enemyMoved = true;
        }
        // Within ideal distance range (100-170), stay in position, prepare to attack
      } else {
        // Beyond detection range - patrol mode
        _patrolEnemy(enemy, dt);
        enemyMoved = true;
      }
    }

    if (enemyMoved) {
      _stateChanged = true;
    }
  }

  void _moveEnemyTowards(MapEnemy enemy, Position target, double dt, double speed) {
    final dx = target.x - enemy.position.x;
    final dy = target.y - enemy.position.y;
    final distance = sqrt(dx * dx + dy * dy);

    if (distance > 0) {
      final step = (speed * dt).clamp(0.0, distance);
      enemy.position.x += (dx / distance) * step;
      enemy.position.y += (dy / distance) * step;
    }

    // Limit enemy within map boundaries
    if (_currentArea != null) {
      enemy.position.x = enemy.position.x.clamp(enemyRadius, _currentArea!.width - enemyRadius);
      enemy.position.y = enemy.position.y.clamp(enemyRadius, _currentArea!.height - enemyRadius);
    }
  }

  void _moveEnemyAway(MapEnemy enemy, Position target, double dt) {
    final dx = target.x - enemy.position.x;
    final dy = target.y - enemy.position.y;
    final distance = sqrt(dx * dx + dy * dy);

    if (distance > 0) {
      // Retreat direction opposite to target
      final step = enemyRetreatSpeed * dt;
      enemy.position.x -= (dx / distance) * step;
      enemy.position.y -= (dy / distance) * step;
    }

    // Limit enemy within map boundaries
    if (_currentArea != null) {
      enemy.position.x = enemy.position.x.clamp(enemyRadius, _currentArea!.width - enemyRadius);
      enemy.position.y = enemy.position.y.clamp(enemyRadius, _currentArea!.height - enemyRadius);
    }
  }

  void _patrolEnemy(MapEnemy enemy, double dt) {
    enemy.patrolTimer += dt;

    // Choose new patrol point every 3-5 seconds
    if (enemy.patrolTimer >= 3.0 || enemy.targetPosition == null) {
      enemy.targetPosition = Position(
        x: enemy.position.x + (_random.nextDouble() - 0.5) * 150,
        y: enemy.position.y + (_random.nextDouble() - 0.5) * 150,
      );
      enemy.patrolTimer = 0;
    }

    if (enemy.targetPosition != null) {
      _moveEnemyTowards(enemy, enemy.targetPosition!, dt, enemyPatrolSpeed);
    }
  }

  void _updatePatrol() {
    if (_currentArea == null) return;

    // Check if within 3 seconds of manual control
    final timeSinceManualMove = DateTime.now().difference(_lastManualMoveTime).inSeconds;
    if (timeSinceManualMove < 3) {
      _patrolTarget = null;
      return;
    }

    // Auto-patrol: if enemy in detection range, move to attack range
    MapEnemy? nearestEnemy;
    double nearestDistance = double.infinity;

    for (final enemy in _enemies) {
      if (enemy.isDead) continue;
      final distanceSq = enemy.position.distanceTo(_playerPosition);
      final distance = sqrt(distanceSq);

      if (distance <= enemyDetectionRange && distance < nearestDistance) {
        nearestEnemy = enemy;
        nearestDistance = distance;
      }
    }

    // If enemy found, move to attack range
    if (nearestEnemy != null) {
      // If already in attack range, stop moving
      if (nearestDistance <= playerAttackRange) {
        _patrolTarget = null;
        return;
      }

      // Otherwise continue approaching enemy
      final dx = nearestEnemy.position.x - _playerPosition.x;
      final dy = nearestEnemy.position.y - _playerPosition.y;
      final distance = sqrt(dx * dx + dy * dy);

      if (distance > 0) {
        final speed = 4.0;
        movePlayer((dx / distance) * speed, (dy / distance) * speed);
      }
      return;
    }

    // No enemies, continue patrolling
    if (_patrolTarget == null || _playerPosition.distanceTo(_patrolTarget!) < 100) {
      _patrolTarget = Position(
        x: _random.nextDouble() * _currentArea!.width,
        y: _random.nextDouble() * _currentArea!.height,
      );
    }

    final dx = _patrolTarget!.x - _playerPosition.x;
    final dy = _patrolTarget!.y - _playerPosition.y;
    final distance = sqrt(dx * dx + dy * dy);

    if (distance > 0) {
      final speed = 4.0;
      movePlayer((dx / distance) * speed, (dy / distance) * speed);
    }
  }

  void _checkEnemyCollision() {
    if (_player == null) {
      return;
    }

    for (final enemy in _enemies) {
      if (enemy.isDead) continue;

      final distance = enemy.position.distanceTo(_playerPosition);
      if (distance < 2500) {
        // Only trigger collision shake effect on manual movement
        if (_manualMove && !_encounterEffectActive) {
          _triggerEncounterEffect();
        }
        break;
      }
    }
  }

  void _updateCombat(double dt) {
    if (_currentArea == null || _player == null || _playerDead) return;

    // Check if attack animation ended (attack animation lasts 1000ms)
    if (_isPlayerAttacking && _playerAttackAnimStart != null) {
      final animDuration = DateTime.now().difference(_playerAttackAnimStart!).inMilliseconds;
      if (animDuration >= 1000) {
        _isPlayerAttacking = false;
        _playerAttackAnimStart = null;
        _stateChanged = true;
      }
    }

    // Check if hurt animation ended (hurt animation lasts 800ms)
    if (_isPlayerHurt && _playerHurtAnimStart != null) {
      final animDuration = DateTime.now().difference(_playerHurtAnimStart!).inMilliseconds;
      if (animDuration >= 800) {
        _isPlayerHurt = false;
        _playerHurtAnimStart = null;
        _stateChanged = true;
      }
    }

    // Use attack speed with buff bonuses
    final attackInterval = (1.0 / _currentAttackSpeed.clamp(0.2, 10.0));

    // Ensure attack interval is at least 1 second to allow animation to complete
    final minAttackInterval = 1.0; // 1000ms, matches animation duration
    final effectiveAttackInterval = attackInterval < minAttackInterval ? minAttackInterval : attackInterval;

    final canAttack = DateTime.now().difference(_lastPlayerAttack).inMilliseconds / 1000.0 >= effectiveAttackInterval;
    if (!canAttack) return;

    // 玩家攻击范围
    MapEnemy? closest;
    double closestDist = double.infinity;
    for (final enemy in _enemies) {
      if (enemy.isDead) continue;
      final d = enemy.position.distanceTo(_playerPosition);

      if (d <= playerAttackRangeSq && d < closestDist) {
        closest = enemy;
        closestDist = d;
      }
    }

    if (closest == null) return;

    // Trigger attack animation
    _isPlayerAttacking = true;
    _playerAttackAnimStart = DateTime.now();
    _stateChanged = true;

    final targetEnemy = closest;

    // Delay damage until attack animation reaches second frame (500ms later, when swinging sword)
    Future.delayed(const Duration(milliseconds: 500), () {
      if (targetEnemy.isDead) return;

      // Percentage damage formula
      final atk = _currentAttack;
      final def = targetEnemy.defense;
      final atkDefRatio = atk / (atk + def);
      final dmgPercent = (atkDefRatio * 0.20).clamp(0.05, 0.20);
      final dmg = targetEnemy.maxHealth * dmgPercent;
      targetEnemy.currentHealth = (targetEnemy.currentHealth - dmg).clamp(0.0, targetEnemy.maxHealth);

      // Trigger enemy hurt animation
      targetEnemy.isHurt = true;
      targetEnemy.lastAnimationChange = DateTime.now();

      _inCombatWithEnemyId = targetEnemy.id;
      _playerShaking = true;
      _stateChanged = true;
      notifyListeners();

      Future.delayed(const Duration(milliseconds: 400), () {
        targetEnemy.isHurt = false;
        _stateChanged = true;
        notifyListeners();
      });

      Future.delayed(const Duration(milliseconds: 200), () {
        _playerShaking = false;
        _stateChanged = true;
        notifyListeners();
      });

      if (targetEnemy.currentHealth <= 0) {
        targetEnemy.isDead = true;
        _inCombatWithEnemyId = null;

        final deathEffect = DeathEffectData(
          id: 'death_${DateTime.now().millisecondsSinceEpoch}',
          position: targetEnemy.position,
        );
        _deathEffects.add(deathEffect);

        _generateLoot(targetEnemy);

        Future.delayed(const Duration(milliseconds: 1500), () {
          _deathEffects.removeWhere((e) => e.id == deathEffect.id);
          _stateChanged = true;
          notifyListeners();
        });

        _enemies.remove(targetEnemy);
        _stateChanged = true;
      }

      notifyListeners();
    });

    _lastPlayerAttack = DateTime.now();
  }

  void _updateEnemyAttacks(double dt) {
    if (_currentArea == null || _player == null || _playerDead) return;

    // Enemy attack interval at least 1.5 seconds, slower than player
    const minEnemyAttackInterval = 1.5;

    for (final enemy in _enemies) {
      if (enemy.isDead) continue;

      final distance = enemy.position.distanceTo(_playerPosition);
      if (distance > enemyAttackRangeSq) continue;

      // Check if can attack
      final lastAttack = _lastEnemyAttack[enemy.id] ?? DateTime.fromMillisecondsSinceEpoch(0);
      final timeSinceLastAttack = DateTime.now().difference(lastAttack).inMilliseconds / 1000.0;
      if (timeSinceLastAttack < minEnemyAttackInterval) continue;

      // Trigger enemy attack animation
      enemy.isAttacking = true;
      enemy.lastAnimationChange = DateTime.now();

      // Create enemy attack effect
      final effect = AttackEffect(
        id: 'enemy_attack_${DateTime.now().millisecondsSinceEpoch}',
        start: enemy.position,
        target: _playerPosition,
        isPlayerAttack: false,
      );
      _attackEffects.add(effect);
      _lastEnemyAttack[enemy.id] = DateTime.now();
      _stateChanged = true;
      notifyListeners();

      // Cancel attack state after 300ms
      Future.delayed(const Duration(milliseconds: 300), () {
        enemy.isAttacking = false;
        _stateChanged = true;
        notifyListeners();
      });

      // Delay damage
      Future.delayed(const Duration(milliseconds: 400), () {
        if (_player == null || _playerDead) return;

        // Trigger player hurt animation
        _isPlayerHurt = true;
        _playerHurtAnimStart = DateTime.now();

        // Enemy damage calculation
        final enemyAtk = enemy.attack;
        final playerDef = _currentDefense;
        final atkDefRatio = enemyAtk / (enemyAtk + playerDef);
        final dmgPercent = (atkDefRatio * 0.15).clamp(0.03, 0.15);
        final dmg = _currentMaxHealth * dmgPercent;
        _player!.currentHealth = (_player!.currentHealth - dmg).clamp(0.0, _currentMaxHealth);

        if (_player!.currentHealth <= 0) {
          _handlePlayerDeath();
        }

        _attackEffects.removeWhere((e) => e.id == effect.id);
        notifyListeners();
      });
    }
  }

  void _handlePlayerDeath() {
    _playerDead = true;
    _respawnCountdown = 10;
    _player!.currentHealth = 0;

    // Create player death effect
    final deathEffect = DeathEffectData(
      id: 'player_death_${DateTime.now().millisecondsSinceEpoch}',
      position: _playerPosition,
    );
    _deathEffects.add(deathEffect);

    Future.delayed(const Duration(milliseconds: 1500), () {
      _deathEffects.removeWhere((e) => e.id == deathEffect.id);
      notifyListeners();
    });

    // Start respawn countdown
    _respawnTimer?.cancel();
    _respawnTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _respawnCountdown--;
      notifyListeners();

      if (_respawnCountdown <= 0) {
        timer.cancel();
        _respawnPlayer();
      }
    });

    notifyListeners();
  }

  void _respawnPlayer() {
    if (_player == null) return;

    _playerDead = false;
    _respawnCountdown = 0;
    _player!.currentHealth = _player!.actualMaxHealth;

    // Teleport to map center
    if (_currentArea != null) {
      _playerPosition = Position(x: _currentArea!.width / 2, y: _currentArea!.height / 2);
    }

    notifyListeners();
  }

  void _triggerEncounterEffect() {
    _encounterEffectActive = true;
    notifyListeners();

    Timer(const Duration(milliseconds: 800), () {
      _encounterEffectActive = false;
      notifyListeners();
    });
  }

  void removeEnemy(String enemyId) {
    _enemies.removeWhere((e) => e.id == enemyId);
    notifyListeners();
  }

  // 使用技能
  bool useSkill(String skillId) {
    if (_player == null || _playerDead) return false;

    final skill = Skill.getSkillById(skillId);
    if (skill == null) return false;

    // Check CD
    final cooldown = _skillCooldowns[skillId];
    if (cooldown != null && !cooldown.isReady(skill.cooldown)) {
      return false;
    }

    // Record usage time
    _skillCooldowns[skillId] = SkillCooldown(
      skillId: skillId,
      lastUsed: DateTime.now(),
    );

    // Execute effect based on skill type
    if (skill.type == 'attack') {
      _useAttackSkill(skill);
    } else if (skill.type == 'heal') {
      _useHealSkill(skill);
    } else if (skill.type == 'buff') {
      _useBuffSkill(skill);
    }

    notifyListeners();
    return true;
  }

  void _useAttackSkill(Skill skill) {
    // Find nearest enemy
    MapEnemy? closest;
    double closestDist = double.infinity;

    for (final enemy in _enemies) {
      if (enemy.isDead) continue;
      final d = enemy.position.distanceTo(_playerPosition);
      if (d <= playerAttackRangeSq && d < closestDist) {
        closest = enemy;
        closestDist = d;
      }
    }

    if (closest == null) return;

    // Create skill effect
    final effect = SkillEffectData(
      id: 'skill_${DateTime.now().millisecondsSinceEpoch}',
      skillId: skill.id,
      position: _playerPosition,
      target: closest.position,
    );
    _skillEffects.add(effect);

    final targetEnemy = closest;

    // Delay damage
    Future.delayed(Duration(milliseconds: skill.element == 'fire' ? 600 : 400), () {
      if (targetEnemy.isDead) return;

      // Calculate damage
      final baseDamage = _currentAttack * skill.damageMultiplier;
      final def = targetEnemy.defense;
      final atkDefRatio = baseDamage / (baseDamage + def);
      final dmgPercent = (atkDefRatio * 0.25).clamp(0.08, 0.30);
      final dmg = targetEnemy.maxHealth * dmgPercent;
      targetEnemy.currentHealth = (targetEnemy.currentHealth - dmg).clamp(0.0, targetEnemy.maxHealth);

      if (targetEnemy.currentHealth <= 0) {
        targetEnemy.isDead = true;
        _inCombatWithEnemyId = null;

        final deathEffect = DeathEffectData(
          id: 'death_${DateTime.now().millisecondsSinceEpoch}',
          position: targetEnemy.position,
        );
        _deathEffects.add(deathEffect);

        _generateLoot(targetEnemy);

        Future.delayed(const Duration(milliseconds: 1500), () {
          _deathEffects.removeWhere((e) => e.id == deathEffect.id);
          notifyListeners();
        });

        _enemies.remove(targetEnemy);
      }

      _skillEffects.removeWhere((e) => e.id == effect.id);
      notifyListeners();
    });
  }

  void _useHealSkill(Skill skill) {
    if (_player == null || skill.healAmount == null) return;

    // Create heal effect
    final effect = SkillEffectData(
      id: 'skill_${DateTime.now().millisecondsSinceEpoch}',
      skillId: skill.id,
      position: _playerPosition,
    );
    _skillEffects.add(effect);

    // Restore health
    final healAmount = _currentMaxHealth * skill.healAmount!;
    _player!.currentHealth = (_player!.currentHealth + healAmount).clamp(0.0, _currentMaxHealth);

    Future.delayed(const Duration(milliseconds: 1000), () {
      _skillEffects.removeWhere((e) => e.id == effect.id);
      notifyListeners();
    });
  }

  void _useBuffSkill(Skill skill) {
    if (_player == null || skill.buffEffects == null) return;

    // Create buff effect
    final effect = SkillEffectData(
      id: 'skill_${DateTime.now().millisecondsSinceEpoch}',
      skillId: skill.id,
      position: _playerPosition,
    );
    _skillEffects.add(effect);

    // Add buff effect
    final buff = ActiveBuff(
      skillId: skill.id,
      effects: skill.buffEffects!,
      startTime: DateTime.now(),
      duration: skill.duration,
    );

    // Remove old buff of same type
    _activeBuffs.removeWhere((b) => b.skillId == skill.id);
    _activeBuffs.add(buff);

    // Apply buff effects
    _applyBuffEffects();

    Future.delayed(const Duration(milliseconds: 800), () {
      _skillEffects.removeWhere((e) => e.id == effect.id);
      notifyListeners();
    });
  }

  // Apply all buff effects
  void _applyBuffEffects() {
    // Remove expired buffs
    _activeBuffs.removeWhere((buff) => buff.isExpired);
    notifyListeners();
  }

  // Get current attack (including buff bonuses)
  double get _currentAttack {
    if (_player == null) return 0;
    double attack = _player!.actualAttack;

    for (final buff in _activeBuffs) {
      if (buff.effects.containsKey('attack')) {
        attack *= buff.effects['attack']!;
      }
    }

    return attack;
  }

  // Get current defense (including buff bonuses)
  double get _currentDefense {
    if (_player == null) return 0;
    double defense = _player!.actualDefense;

    for (final buff in _activeBuffs) {
      if (buff.effects.containsKey('defense')) {
        defense *= buff.effects['defense']!;
      }
    }

    return defense;
  }

  // Get current attack speed (including buff bonuses)
  double get _currentAttackSpeed {
    if (_player == null) return 1.0;
    double speed = _player!.actualAttackSpeed;

    for (final buff in _activeBuffs) {
      if (buff.effects.containsKey('attack_speed')) {
        speed *= buff.effects['attack_speed']!;
      }
    }

    return speed;
  }

  // Get current max health (including buff bonuses)
  double get _currentMaxHealth {
    if (_player == null) return 0;
    double maxHealth = _player!.actualMaxHealth;

    for (final buff in _activeBuffs) {
      if (buff.effects.containsKey('max_health')) {
        maxHealth *= buff.effects['max_health']!;
      }
    }

    return maxHealth;
  }

  // Get skill remaining cooldown
  int getSkillRemainingCooldown(String skillId) {
    final skill = Skill.getSkillById(skillId);
    if (skill == null) return 0;

    final cooldown = _skillCooldowns[skillId];
    if (cooldown == null) return 0;

    return cooldown.remainingSeconds(skill.cooldown);
  }

  @override
  void dispose() {
    _leaveMapOnline();
    _stopTimers();
    _positionSyncTimer?.cancel();
    _socketService?.removeListener(_handleSocketStatusChanged);
    super.dispose();
  }

  // Generate loot
  void _generateLoot(MapEnemy enemy) {
    final lootId = 'loot_${DateTime.now().millisecondsSinceEpoch}';

    // Guaranteed spirit stone drop
    final spiritStones = 50 + _random.nextInt(100); // 50-150 spirit stones
    _lootDrops.add(LootDrop(
      id: '${lootId}_spirit',
      position: enemy.position,
      type: 'spirit_stone',
      amount: spiritStones,
      isBeingCollected: true, // Start collection animation immediately
    ));

    // 70% chance to drop materials (easier to obtain than exp pills)
    if (_random.nextDouble() < 0.7) {
      final materials = _getMaterialsByEnemyType(enemy.template.type);
      if (materials.isNotEmpty) {
        final material = materials[_random.nextInt(materials.length)];
        final materialCount = 1 + _random.nextInt(3); // 1-3 materials

        // Add material via callback, let GameProvider handle saving
        onMaterialPickup?.call(material, materialCount);
        debugPrint('💎 Obtained material: $material x$materialCount');
      }
    }

    // 50% chance to drop exp pill
    if (_random.nextDouble() < 0.5) {
      final expPills = 1 + _random.nextInt(3); // 1-3 exp pills
      _lootDrops.add(LootDrop(
        id: '${lootId}_exp',
        position: Position(x: enemy.position.x + 30, y: enemy.position.y),
        type: 'exp_pill',
        amount: expPills,
        isBeingCollected: true, // Start collection animation immediately
      ));
    }

    // 10% chance to drop equipment
    if (_random.nextDouble() < 0.1) {
      final equipment = _generateRandomEquipment();
      _lootDrops.add(LootDrop(
        id: '${lootId}_equip',
        position: Position(x: enemy.position.x - 30, y: enemy.position.y),
        type: 'equipment',
        equipment: equipment,
        isBeingCollected: true, // Start collection animation immediately
      ));
    }

    notifyListeners();
  }

  // Get material list by enemy type
  List<String> _getMaterialsByEnemyType(EnemyType type) {
    switch (type) {
      case EnemyType.beast:
        return ['beast_hide', 'beast_bone', 'beast_fang'];
      case EnemyType.demon:
        return ['magic_crystal', 'demon_core', 'shadow_essence'];
      case EnemyType.cultivator:
        return ['spirit_herbs', 'pill_fragment', 'technique_fragment'];
      case EnemyType.spirit:
        return ['spirit_stone_fragment', 'elemental_essence', 'soul_crystal'];
    }
  }

  // Generate random equipment
  EquipmentItem _generateRandomEquipment() {
    final equipmentTypes = [
      {'name': 'Iron Sword', 'desc': 'Attack +', 'icon': Icons.flash_on, 'color': Colors.grey, 'slot': 1, 'stat': 'attack'},
      {'name': 'Steel Armor', 'desc': 'Defense +', 'icon': Icons.shield, 'color': Colors.blue, 'slot': 2, 'stat': 'defense'},
      {'name': 'Mage Hat', 'desc': 'Mana +', 'icon': Icons.auto_awesome, 'color': Colors.purple, 'slot': 3, 'stat': 'mana'},
      {'name': 'Bracers', 'desc': 'Attack +', 'icon': Icons.fitness_center, 'color': Colors.orange, 'slot': 4, 'stat': 'attack'},
      {'name': 'War Boots', 'desc': 'Defense +', 'icon': Icons.directions_run, 'color': Colors.green, 'slot': 5, 'stat': 'defense'},
    ];

    final type = equipmentTypes[_random.nextInt(equipmentTypes.length)];
    final baseValue = 15 + _random.nextInt(35); // 15-50

    switch (type['stat'] as String) {
      case 'attack':
        return EquipmentItem(
          type['name'] as String,
          '${type['desc']}$baseValue',
          type['icon'] as IconData,
          type['color'] as Color,
          type['slot'] as int,
          attackBonus: baseValue.toDouble(),
          iconPath: GameIcons.getIconPath(type['name'] as String),
        );
      case 'defense':
        return EquipmentItem(
          type['name'] as String,
          '${type['desc']}$baseValue',
          type['icon'] as IconData,
          type['color'] as Color,
          type['slot'] as int,
          defenseBonus: baseValue.toDouble(),
          iconPath: GameIcons.getIconPath(type['name'] as String),
        );
      case 'mana':
        return EquipmentItem(
          type['name'] as String,
          '${type['desc']}$baseValue',
          type['icon'] as IconData,
          type['color'] as Color,
          type['slot'] as int,
          manaBonus: baseValue.toDouble(),
          iconPath: GameIcons.getIconPath(type['name'] as String),
        );
      default:
        return EquipmentItem(
          type['name'] as String,
          '${type['desc']}$baseValue',
          type['icon'] as IconData,
          type['color'] as Color,
          type['slot'] as int,
          attackBonus: baseValue.toDouble(),
          iconPath: GameIcons.getIconPath(type['name'] as String),
        );
    }
  }

  // Check and auto-pickup loot (deprecated, now collected immediately after kill)
  void _checkLootPickup() {
    // No longer need to check distance, loot is marked as isBeingCollected when generated
  }

  // Complete loot collection (called after animation ends)
  void completeLootCollection(String lootId) {
    final lootIndex = _lootDrops.indexWhere((l) => l.id == lootId);
    if (lootIndex == -1) return;

    final loot = _lootDrops[lootIndex];

    // Add to player inventory
    switch (loot.type) {
      case 'spirit_stone':
        _player!.spiritStones += loot.amount!;
        debugPrint('💰 Picked up ${loot.amount} spirit stones');
        break;
      case 'exp_pill':
        onItemPickup?.call('Experience Pill', loot.amount!);
        debugPrint('💊 Picked up ${loot.amount} experience pills');
        break;
      case 'equipment':
        onEquipmentPickup?.call(loot.equipment!);
        debugPrint('⚔️ Picked up equipment: ${loot.equipment!.displayName}');
        break;
    }

    // Remove loot
    _lootDrops.removeAt(lootIndex);
    _stateChanged = true;
    notifyListeners();
  }

  // Pickup loot (for external calls)
  LootDrop? pickupLoot(String lootId) {
    final lootIndex = _lootDrops.indexWhere((l) => l.id == lootId);
    if (lootIndex == -1) return null;

    final loot = _lootDrops[lootIndex];
    _lootDrops.removeAt(lootIndex);
    notifyListeners();
    return loot;
  }
}
