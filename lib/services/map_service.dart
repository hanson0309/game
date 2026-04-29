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
import '../utils/game_icons.dart';

class LootDrop {
  final String id;
  final Position position;
  final String type; // 'spirit_stone', 'exp_pill', 'equipment'
  final int? amount; // 灵石或经验丹数量
  final EquipmentItem? equipment; // 装备
  final DateTime createdAt;
  bool isBeingCollected; // 是否正在被收集（播放飞向玩家动画）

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
  final bool isPlayerAttack; // true = 玩家攻击, false = 敌人攻击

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
  bool isAttacking; // 是否正在攻击
  bool isHurt; // 是否受伤
  DateTime? lastAnimationChange; // 上次动画状态改变时间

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
  final int duration; // 秒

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
  // 距离常量定义（像素单位）
  static const double playerRadius = 35.0; // 玩家碰撞半径
  static const double enemyRadius = 30.0; // 敌人碰撞半径
  static const double healthBarOffset = 63.0;

  // 战斗距离设计
  static const double playerAttackRange = 90.0; // 玩家攻击距离（更近）
  static const double playerAttackRangeSq = playerAttackRange * playerAttackRange; // 8100

  static const double enemyDetectionRange = 250.0; // 敌人发现玩家距离
  static const double enemyDetectionRangeSq = enemyDetectionRange * enemyDetectionRange; // 62500

  static const double enemyAttackRange = 90.0; // 敌人攻击距离（更近，与玩家相同）
  static const double enemyAttackRangeSq = enemyAttackRange * enemyAttackRange; // 8100

  static const double enemyIdealDistance = 80.0; // 敌人理想保持距离
  static const double enemyIdealDistanceSq = enemyIdealDistance * enemyIdealDistance; // 6400

  static const double enemyMinDistance = 60.0; // 敌人最小距离（太近会后退）
  static const double enemyMinDistanceSq = enemyMinDistance * enemyMinDistance; // 10000

  static const double enemyMaxDistance = 170.0; // 敌人最大距离（太远会靠近）
  static const double enemyMaxDistanceSq = enemyMaxDistance * enemyMaxDistance; // 28900

  static const double lootPickupRange = 200.0;
  static const double lootPickupRangeSq = lootPickupRange * lootPickupRange; // 40000

  // AI行为参数
  static const double enemyMoveSpeed = 100.0; // 敌人移动速度（像素/秒）
  static const double enemyPatrolSpeed = 60.0; // 敌人巡逻速度
  static const double enemyChaseSpeed = 120.0; // 敌人追击速度
  static const double enemyRetreatSpeed = 110.0; // 敌人后退速度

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
  final Map<String, DateTime> _lastEnemyAttack = {}; // 每个敌人的上次攻击时间
  bool _manualMove = false;
  DateTime _lastManualMoveTime = DateTime.now();
  bool _playerDead = false;
  int _respawnCountdown = 0;
  Timer? _respawnTimer;
  bool _stateChanged = false; // 标记状态是否改变

  // 玩家动画状态
  bool _isPlayerMoving = false;
  bool _isPlayerAttacking = false;
  DateTime? _playerAttackAnimStart;
  bool _isPlayerHurt = false;
  DateTime? _playerHurtAnimStart;

  // 战利品拾取回调
  Function(String itemName, int amount)? onItemPickup;
  Function(EquipmentItem equipment)? onEquipmentPickup;
  Function(String materialId, int amount)? onMaterialPickup;

  MapService();

  MapArea? get currentArea => _currentArea;
  Position get playerPosition => _playerPosition;
  List<MapEnemy> get enemies => _enemies.where((e) => !e.isDead).toList();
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

  void enterArea(String areaId) {
    final area = MapArea.getAreaById(areaId);
    if (area == null) return;

    if (kDebugMode) {
      print('[MapService] ========== 进入区域: ${area.name} ==========');
    }

    _currentArea = area;
    _playerPosition = Position(x: area.width / 2, y: area.height / 2);
    _enemies.clear();
    _spawnInitialEnemies();
    _startTimers();

    if (kDebugMode) {
      print('[MapService] 区域初始化完成 - 敌人数: ${_enemies.length}');
    }
    notifyListeners();
  }

  void exitArea() {
    if (kDebugMode) {
      print('[MapService] 退出区域');
    }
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

    // 检测是否在移动（但攻击或受伤时不算移动）
    if (!_isPlayerAttacking && !_isPlayerHurt) {
      _isPlayerMoving = (dx.abs() > 0.1 || dy.abs() > 0.1);
    } else {
      // 攻击或受伤时强制停止移动动画
      _isPlayerMoving = false;
    }

    // 使用常量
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
    // 已删除手动巡逻切换，现在自动巡逻
  }

  void _startTimers() {
    _updateTimer?.cancel();
    _spawnTimer?.cancel();

    if (kDebugMode) {
      print('[MapService] 启动定时器 - 刷新间隔: ${_currentArea!.spawnInterval}秒, 最大敌人数: ${_currentArea!.maxEnemies}');
    }

    _updateTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      final now = DateTime.now();
      final dt = now.difference(_lastUpdate).inMilliseconds / 1000.0;
      _lastUpdate = now;

      _stateChanged = false; // 重置状态标记

      _updateEnemies(dt);
      _updatePatrol();
      _updateCombat(dt);
      _updateEnemyAttacks(dt);
      _checkLootPickup();

      // 只在状态真正改变时才通知UI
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
      print('[MapService] 停止定时器');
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

    // 按玩家境界倍率缩放敌人，防止高境界秒杀低级敌人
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

    final minDistance = 400.0; // 增加最小生成距离，避免刚进入就遇敌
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

      // 敌人AI状态机
      if (actualDistance <= enemyDetectionRange) {
        // 在检测范围内 - 战斗模式
        if (actualDistance < enemyMinDistance) {
          // 太近了，后退保持距离
          _moveEnemyAway(enemy, _playerPosition, dt);
          enemyMoved = true;
        } else if (actualDistance > enemyMaxDistance) {
          // 太远了，追击靠近
          _moveEnemyTowards(enemy, _playerPosition, dt, enemyChaseSpeed);
          enemyMoved = true;
        }
        // 在理想距离范围内（100-170），保持位置不动，准备攻击
      } else {
        // 超出检测范围 - 巡逻模式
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

    // 限制敌人在地图边界内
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
      // 后退方向与目标相反
      final step = enemyRetreatSpeed * dt;
      enemy.position.x -= (dx / distance) * step;
      enemy.position.y -= (dy / distance) * step;
    }

    // 限制敌人在地图边界内
    if (_currentArea != null) {
      enemy.position.x = enemy.position.x.clamp(enemyRadius, _currentArea!.width - enemyRadius);
      enemy.position.y = enemy.position.y.clamp(enemyRadius, _currentArea!.height - enemyRadius);
    }
  }

  void _patrolEnemy(MapEnemy enemy, double dt) {
    enemy.patrolTimer += dt;

    // 每3-5秒随机选择新的巡逻点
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

    // 检查是否在手动控制后3秒内
    final timeSinceManualMove = DateTime.now().difference(_lastManualMoveTime).inSeconds;
    if (timeSinceManualMove < 3) {
      _patrolTarget = null;
      return;
    }

    // 自动巡逻：检测范围内有敌人，移动到攻击范围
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

    // 如果发现敌人，移动到攻击范围
    if (nearestEnemy != null) {
      // 如果已经在攻击范围内，停止移动
      if (nearestDistance <= playerAttackRange) {
        _patrolTarget = null;
        return;
      }

      // 否则继续靠近敌人
      final dx = nearestEnemy.position.x - _playerPosition.x;
      final dy = nearestEnemy.position.y - _playerPosition.y;
      final distance = sqrt(dx * dx + dy * dy);

      if (distance > 0) {
        final speed = 4.0;
        movePlayer((dx / distance) * speed, (dy / distance) * speed);
      }
      return;
    }

    // 没有敌人，继续巡逻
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
        // 只有手动移动才触发碰撞震动效果
        if (_manualMove && !_encounterEffectActive) {
          _triggerEncounterEffect();
        }
        break;
      }
    }
  }

  void _updateCombat(double dt) {
    if (_currentArea == null || _player == null || _playerDead) return;

    // 检查攻击动画是否结束（攻击动画持续1000ms）
    if (_isPlayerAttacking && _playerAttackAnimStart != null) {
      final animDuration = DateTime.now().difference(_playerAttackAnimStart!).inMilliseconds;
      if (animDuration >= 1000) {
        _isPlayerAttacking = false;
        _playerAttackAnimStart = null;
        _stateChanged = true;
      }
    }

    // 检查受伤动画是否结束（受伤动画持续800ms）
    if (_isPlayerHurt && _playerHurtAnimStart != null) {
      final animDuration = DateTime.now().difference(_playerHurtAnimStart!).inMilliseconds;
      if (animDuration >= 800) {
        _isPlayerHurt = false;
        _playerHurtAnimStart = null;
        _stateChanged = true;
      }
    }

    // 使用带buff加成的攻击速度
    final attackInterval = (1.0 / _currentAttackSpeed.clamp(0.2, 10.0));

    // 确保攻击间隔至少为1秒，让动画有时间播放完
    final minAttackInterval = 1.0; // 1000ms，与动画时长一致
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

    // 触发攻击动画
    _isPlayerAttacking = true;
    _playerAttackAnimStart = DateTime.now();
    _stateChanged = true;

    final targetEnemy = closest;

    // 延迟伤害，等攻击动画播放到第二帧（500ms后，挥剑时）
    Future.delayed(const Duration(milliseconds: 500), () {
      if (targetEnemy.isDead) return;

      // 百分比伤害公式
      final atk = _currentAttack;
      final def = targetEnemy.defense;
      final atkDefRatio = atk / (atk + def);
      final dmgPercent = (atkDefRatio * 0.20).clamp(0.05, 0.20);
      final dmg = targetEnemy.maxHealth * dmgPercent;
      targetEnemy.currentHealth = (targetEnemy.currentHealth - dmg).clamp(0.0, targetEnemy.maxHealth);

      // 触发敌人受伤动画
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

    // 敌人攻击间隔至少1.5秒，比玩家慢一些
    const minEnemyAttackInterval = 1.5;

    for (final enemy in _enemies) {
      if (enemy.isDead) continue;

      final distance = enemy.position.distanceTo(_playerPosition);
      if (distance > enemyAttackRangeSq) continue;

      // 检查是否可以攻击
      final lastAttack = _lastEnemyAttack[enemy.id] ?? DateTime.fromMillisecondsSinceEpoch(0);
      final timeSinceLastAttack = DateTime.now().difference(lastAttack).inMilliseconds / 1000.0;
      if (timeSinceLastAttack < minEnemyAttackInterval) continue;

      // 触发敌人攻击动画
      enemy.isAttacking = true;
      enemy.lastAnimationChange = DateTime.now();

      // 创建敌人攻击特效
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

      // 300ms后取消攻击状态
      Future.delayed(const Duration(milliseconds: 300), () {
        enemy.isAttacking = false;
        _stateChanged = true;
        notifyListeners();
      });

      // 延迟伤害
      Future.delayed(const Duration(milliseconds: 400), () {
        if (_player == null || _playerDead) return;

        // 触发玩家受伤动画
        _isPlayerHurt = true;
        _playerHurtAnimStart = DateTime.now();

        // 敌人伤害计算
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

    // 创建玩家死亡特效
    final deathEffect = DeathEffectData(
      id: 'player_death_${DateTime.now().millisecondsSinceEpoch}',
      position: _playerPosition,
    );
    _deathEffects.add(deathEffect);

    Future.delayed(const Duration(milliseconds: 1500), () {
      _deathEffects.removeWhere((e) => e.id == deathEffect.id);
      notifyListeners();
    });

    // 开始复活倒计时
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

    // 传送到地图中心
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

    // 检查CD
    final cooldown = _skillCooldowns[skillId];
    if (cooldown != null && !cooldown.isReady(skill.cooldown)) {
      return false;
    }

    // 记录使用时间
    _skillCooldowns[skillId] = SkillCooldown(
      skillId: skillId,
      lastUsed: DateTime.now(),
    );

    // 根据技能类型执行效果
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
    // 找到最近的敌人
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

    // 创建技能特效
    final effect = SkillEffectData(
      id: 'skill_${DateTime.now().millisecondsSinceEpoch}',
      skillId: skill.id,
      position: _playerPosition,
      target: closest.position,
    );
    _skillEffects.add(effect);

    final targetEnemy = closest;

    // 延迟伤害
    Future.delayed(Duration(milliseconds: skill.element == 'fire' ? 600 : 400), () {
      if (targetEnemy.isDead) return;

      // 计算伤害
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

    // 创建治疗特效
    final effect = SkillEffectData(
      id: 'skill_${DateTime.now().millisecondsSinceEpoch}',
      skillId: skill.id,
      position: _playerPosition,
    );
    _skillEffects.add(effect);

    // 恢复生命值
    final healAmount = _currentMaxHealth * skill.healAmount!;
    _player!.currentHealth = (_player!.currentHealth + healAmount).clamp(0.0, _currentMaxHealth);

    Future.delayed(const Duration(milliseconds: 1000), () {
      _skillEffects.removeWhere((e) => e.id == effect.id);
      notifyListeners();
    });
  }

  void _useBuffSkill(Skill skill) {
    if (_player == null || skill.buffEffects == null) return;

    // 创建buff特效
    final effect = SkillEffectData(
      id: 'skill_${DateTime.now().millisecondsSinceEpoch}',
      skillId: skill.id,
      position: _playerPosition,
    );
    _skillEffects.add(effect);

    // 添加buff效果
    final buff = ActiveBuff(
      skillId: skill.id,
      effects: skill.buffEffects!,
      startTime: DateTime.now(),
      duration: skill.duration,
    );

    // 移除同类型的旧buff
    _activeBuffs.removeWhere((b) => b.skillId == skill.id);
    _activeBuffs.add(buff);

    // 应用buff效果
    _applyBuffEffects();

    Future.delayed(const Duration(milliseconds: 800), () {
      _skillEffects.removeWhere((e) => e.id == effect.id);
      notifyListeners();
    });
  }

  // 应用所有buff效果
  void _applyBuffEffects() {
    // 移除过期的buff
    _activeBuffs.removeWhere((buff) => buff.isExpired);
    notifyListeners();
  }

  // 获取当前攻击力（包含buff加成）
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

  // 获取当前防御力（包含buff加成）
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

  // 获取当前攻击速度（包含buff加成）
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

  // 获取当前最大生命值（包含buff加成）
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

  // 获取技能剩余CD
  int getSkillRemainingCooldown(String skillId) {
    final skill = Skill.getSkillById(skillId);
    if (skill == null) return 0;

    final cooldown = _skillCooldowns[skillId];
    if (cooldown == null) return 0;

    return cooldown.remainingSeconds(skill.cooldown);
  }

  @override
  void dispose() {
    _stopTimers();
    super.dispose();
  }

  // 生成战利品
  void _generateLoot(MapEnemy enemy) {
    final lootId = 'loot_${DateTime.now().millisecondsSinceEpoch}';

    // 必掉灵石
    final spiritStones = 50 + _random.nextInt(100); // 50-150灵石
    _lootDrops.add(LootDrop(
      id: '${lootId}_spirit',
      position: enemy.position,
      type: 'spirit_stone',
      amount: spiritStones,
      isBeingCollected: true, // 立即开始收集动画
    ));

    // 70%几率掉材料（比经验丹更容易获得）
    if (_random.nextDouble() < 0.7) {
      final materials = _getMaterialsByEnemyType(enemy.template.type);
      if (materials.isNotEmpty) {
        final material = materials[_random.nextInt(materials.length)];
        final materialCount = 1 + _random.nextInt(3); // 1-3个材料

        // 通过回调添加材料，让 GameProvider 处理保存
        onMaterialPickup?.call(material, materialCount);
        debugPrint('💎 获得材料: $material x$materialCount');
      }
    }

    // 50%几率掉经验丹
    if (_random.nextDouble() < 0.5) {
      final expPills = 1 + _random.nextInt(3); // 1-3个经验丹
      _lootDrops.add(LootDrop(
        id: '${lootId}_exp',
        position: Position(x: enemy.position.x + 30, y: enemy.position.y),
        type: 'exp_pill',
        amount: expPills,
        isBeingCollected: true, // 立即开始收集动画
      ));
    }

    // 10%几率掉装备
    if (_random.nextDouble() < 0.1) {
      final equipment = _generateRandomEquipment();
      _lootDrops.add(LootDrop(
        id: '${lootId}_equip',
        position: Position(x: enemy.position.x - 30, y: enemy.position.y),
        type: 'equipment',
        equipment: equipment,
        isBeingCollected: true, // 立即开始收集动画
      ));
    }

    notifyListeners();
  }

  // 根据敌人类型获取材料列表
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

  // 生成随机装备
  EquipmentItem _generateRandomEquipment() {
    final equipmentTypes = [
      {'name': '铁剑', 'desc': '攻击力 +', 'icon': Icons.flash_on, 'color': Colors.grey, 'slot': 1, 'stat': 'attack'},
      {'name': '钢甲', 'desc': '防御力 +', 'icon': Icons.shield, 'color': Colors.blue, 'slot': 2, 'stat': 'defense'},
      {'name': '法师帽', 'desc': '法力值 +', 'icon': Icons.auto_awesome, 'color': Colors.purple, 'slot': 3, 'stat': 'mana'},
      {'name': '护腕', 'desc': '攻击力 +', 'icon': Icons.fitness_center, 'color': Colors.orange, 'slot': 4, 'stat': 'attack'},
      {'name': '战靴', 'desc': '防御力 +', 'icon': Icons.directions_run, 'color': Colors.green, 'slot': 5, 'stat': 'defense'},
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

  // 检查并自动拾取战利品（已废弃，现在击杀后立即收集）
  void _checkLootPickup() {
    // 不再需要检查距离，战利品在生成时就已经标记为isBeingCollected
  }

  // 完成战利品收集（动画结束后调用）
  void completeLootCollection(String lootId) {
    final lootIndex = _lootDrops.indexWhere((l) => l.id == lootId);
    if (lootIndex == -1) return;

    final loot = _lootDrops[lootIndex];

    // 添加到玩家背包
    switch (loot.type) {
      case 'spirit_stone':
        _player!.spiritStones += loot.amount!;
        debugPrint('💰 拾取 ${loot.amount} 灵石');
        break;
      case 'exp_pill':
        onItemPickup?.call('经验丹', loot.amount!);
        debugPrint('💊 拾取 ${loot.amount} 个经验丹');
        break;
      case 'equipment':
        onEquipmentPickup?.call(loot.equipment!);
        debugPrint('⚔️ 拾取装备: ${loot.equipment!.displayName}');
        break;
    }

    // 移除战利品
    _lootDrops.removeAt(lootIndex);
    _stateChanged = true;
    notifyListeners();
  }

  // 拾取战利品（供外部调用）
  LootDrop? pickupLoot(String lootId) {
    final lootIndex = _lootDrops.indexWhere((l) => l.id == lootId);
    if (lootIndex == -1) return null;

    final loot = _lootDrops[lootIndex];
    _lootDrops.removeAt(lootIndex);
    notifyListeners();
    return loot;
  }
}
