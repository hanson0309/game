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
  // 常量定义
  static const double playerRadius = 50.0;
  static const double enemyRadius = 45.0;
  static const double healthBarOffset = 63.0;
  static const double attackRange = 160.0;
  static const double attackRangeSq = attackRange * attackRange; // 25600
  static const double detectionRange = 200.0;
  static const double detectionRangeSq = detectionRange * detectionRange; // 40000
  static const double enemyMinRange = 100.0;
  static const double enemyMinRangeSq = enemyMinRange * enemyMinRange; // 10000
  static const double enemyMaxRange = 140.0;
  static const double enemyMaxRangeSq = enemyMaxRange * enemyMaxRange; // 19600
  static const double lootPickupRange = 200.0;
  static const double lootPickupRangeSq = lootPickupRange * lootPickupRange; // 40000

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

  // 战利品拾取回调
  Function(String itemName, int amount)? onItemPickup;
  Function(EquipmentItem equipment)? onEquipmentPickup;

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

    // 敌人圆圈半径为45，确保生成位置在地图内
    const enemyRadius = 45.0;
    final minDistance = 300.0;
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

      final distanceToPlayer = enemy.position.distanceTo(_playerPosition);
      const detectionRange = detectionRangeSq;

      // 在检测范围内追击玩家
      if (distanceToPlayer < detectionRange) {
        final actualDistance = sqrt(distanceToPlayer);
        // 只有在攻击范围外才移动（使用常量定义的范围）
        if (actualDistance < enemyMinRange || actualDistance > enemyMaxRange) {
          _moveEnemyTowards(enemy, _playerPosition, dt);
          enemyMoved = true;
        }
      } else {
        _patrolEnemy(enemy, dt);
        enemyMoved = true;
      }
    }

    if (enemyMoved) {
      _stateChanged = true;
    }
  }

  void _moveEnemyTowards(MapEnemy enemy, Position target, double dt) {
    final dx = target.x - enemy.position.x;
    final dy = target.y - enemy.position.y;
    final distance = sqrt(dx * dx + dy * dy);

    const attackRange = 140.0; // 攻击距离（玩家外圈50 + 敌人外圈45 + 间隙45）
    const minRange = 100.0; // 最小距离，太近会后退

    if (distance < minRange) {
      // 太近了，后退
      const speed = 90.0;
      final step = speed * dt;
      enemy.position.x -= (dx / distance) * step;
      enemy.position.y -= (dy / distance) * step;
    } else if (distance > attackRange) {
      // 太远了，靠近
      const speed = 90.0;
      final step = (speed * dt).clamp(0.0, distance - attackRange);
      enemy.position.x += (dx / distance) * step;
      enemy.position.y += (dy / distance) * step;
    }
    // 在 minRange 和 attackRange 之间，保持不动

    // 限制敌人在地图边界内（敌人圆圈半径45）
    if (_currentArea != null) {
      const enemyRadius = 45.0;
      enemy.position.x = enemy.position.x.clamp(enemyRadius, _currentArea!.width - enemyRadius);
      enemy.position.y = enemy.position.y.clamp(enemyRadius, _currentArea!.height - enemyRadius);
    }
  }

  void _patrolEnemy(MapEnemy enemy, double dt) {
    enemy.patrolTimer += dt;

    if (enemy.patrolTimer >= 3.0 || enemy.targetPosition == null) {
      enemy.targetPosition = Position(
        x: enemy.position.x + (_random.nextDouble() - 0.5) * 100,
        y: enemy.position.y + (_random.nextDouble() - 0.5) * 100,
      );
      enemy.patrolTimer = 0;
    }

    if (enemy.targetPosition != null) {
      _moveEnemyTowards(enemy, enemy.targetPosition!, dt);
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

    // 自动巡逻：遇敌就停下，但继续战斗（不跑点）
    const aggroRange = 140.0;
    for (final enemy in _enemies) {
      if (enemy.isDead) continue;
      final distance = sqrt(enemy.position.distanceTo(_playerPosition));
      if (distance <= aggroRange) {
        _patrolTarget = null;
        // 遇敌后停止巡逻，让战斗系统接管
        return;
      }
    }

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

    // 使用带buff加成的攻击速度
    final attackInterval = (1.0 / _currentAttackSpeed.clamp(0.2, 10.0));
    final canAttack = DateTime.now().difference(_lastPlayerAttack).inMilliseconds / 1000.0 >= attackInterval;
    if (!canAttack) return;

    // 攻击范围：覆盖敌人的保持距离范围
    const attackRangeSq = 25600.0; // 160 * 160，大于敌人的最大保持距离140
    MapEnemy? closest;
    double closestDist = double.infinity;
    for (final enemy in _enemies) {
      if (enemy.isDead) continue;
      final d = enemy.position.distanceTo(_playerPosition);
      if (d <= attackRangeSq && d < closestDist) {
        closest = enemy;
        closestDist = d;
      }
    }

    if (closest == null) return;

    // 创建火球特效
    final effect = AttackEffect(
      id: 'attack_${DateTime.now().millisecondsSinceEpoch}',
      start: _playerPosition,
      target: closest.position,
    );
    _attackEffects.add(effect);
    _stateChanged = true; // 添加了攻击特效

    // 保存敌人引用
    final targetEnemy = closest;

    // 延迟伤害，等火球飞到目标
    Future.delayed(const Duration(milliseconds: 300), () {
      if (targetEnemy.isDead) return;

      // 百分比伤害公式：根据攻防比决定每次扣血比例(5%-20%)，保证5-20回合（使用带buff加成的攻击力）
      final atk = _currentAttack;
      final def = targetEnemy.defense;
      final atkDefRatio = atk / (atk + def);
      final dmgPercent = (atkDefRatio * 0.20).clamp(0.05, 0.20);
      final dmg = targetEnemy.maxHealth * dmgPercent;
      targetEnemy.currentHealth = (targetEnemy.currentHealth - dmg).clamp(0.0, targetEnemy.maxHealth);

      // 标记战斗中的敌人，用于震动效果
      _inCombatWithEnemyId = targetEnemy.id;
      _playerShaking = true;
      _stateChanged = true;
      notifyListeners();

      // 延迟取消震动
      Future.delayed(const Duration(milliseconds: 200), () {
        _playerShaking = false;
        _stateChanged = true;
        notifyListeners();
      });

      if (targetEnemy.currentHealth <= 0) {
        targetEnemy.isDead = true;
        _inCombatWithEnemyId = null;

        // 创建击倒特效
        final deathEffect = DeathEffectData(
          id: 'death_${DateTime.now().millisecondsSinceEpoch}',
          position: targetEnemy.position,
        );
        _deathEffects.add(deathEffect);

        // 生成战利品
        _generateLoot(targetEnemy);

        // 1.5秒后移除特效
        Future.delayed(const Duration(milliseconds: 1500), () {
          _deathEffects.removeWhere((e) => e.id == deathEffect.id);
          _stateChanged = true;
          notifyListeners();
        });

        _enemies.remove(targetEnemy);
        _stateChanged = true;
      }

      // 移除特效
      _attackEffects.removeWhere((e) => e.id == effect.id);
      notifyListeners();
    });

    _lastPlayerAttack = DateTime.now();
  }

  void _updateEnemyAttacks(double dt) {
    if (_currentArea == null || _player == null || _playerDead) return;

    const attackRangeSq = 25600.0; // 160 * 160
    // 使用带buff加成的攻击速度
    final playerAttackInterval = (1.0 / _currentAttackSpeed.clamp(0.2, 10.0));

    for (final enemy in _enemies) {
      if (enemy.isDead) continue;

      final distance = enemy.position.distanceTo(_playerPosition);
      if (distance > attackRangeSq) continue;

      // 检查是否可以攻击（使用和玩家相同的攻击间隔）
      final lastAttack = _lastEnemyAttack[enemy.id] ?? DateTime.fromMillisecondsSinceEpoch(0);
      final timeSinceLastAttack = DateTime.now().difference(lastAttack).inMilliseconds / 1000.0;
      if (timeSinceLastAttack < playerAttackInterval) continue;

      // 创建敌人攻击特效
      final effect = AttackEffect(
        id: 'enemy_attack_${DateTime.now().millisecondsSinceEpoch}',
        start: enemy.position,
        target: _playerPosition,
        isPlayerAttack: false,
      );
      _attackEffects.add(effect);
      _lastEnemyAttack[enemy.id] = DateTime.now();

      // 延迟伤害
      Future.delayed(const Duration(milliseconds: 400), () {
        if (_player == null || _playerDead) return;

        // 敌人伤害计算（使用带buff加成的防御力和最大生命值）
        final enemyAtk = enemy.attack;
        final playerDef = _currentDefense;
        final atkDefRatio = enemyAtk / (enemyAtk + playerDef);
        final dmgPercent = (atkDefRatio * 0.15).clamp(0.03, 0.15);
        final dmg = _currentMaxHealth * dmgPercent;
        _player!.currentHealth = (_player!.currentHealth - dmg).clamp(0.0, _currentMaxHealth);

        // 检查玩家是否死亡
        if (_player!.currentHealth <= 0) {
          _handlePlayerDeath();
        }

        // 移除特效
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
    const attackRangeSq = 25600.0;

    for (final enemy in _enemies) {
      if (enemy.isDead) continue;
      final d = enemy.position.distanceTo(_playerPosition);
      if (d <= attackRangeSq && d < closestDist) {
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

      // 计算伤害（使用带buff加成的攻击力）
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

        // 生成战利品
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

    // 恢复生命值（使用带buff加成的最大生命值）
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
        );
      case 'defense':
        return EquipmentItem(
          type['name'] as String,
          '${type['desc']}$baseValue',
          type['icon'] as IconData,
          type['color'] as Color,
          type['slot'] as int,
          defenseBonus: baseValue.toDouble(),
        );
      case 'mana':
        return EquipmentItem(
          type['name'] as String,
          '${type['desc']}$baseValue',
          type['icon'] as IconData,
          type['color'] as Color,
          type['slot'] as int,
          manaBonus: baseValue.toDouble(),
        );
      default:
        return EquipmentItem(
          type['name'] as String,
          '${type['desc']}$baseValue',
          type['icon'] as IconData,
          type['color'] as Color,
          type['slot'] as int,
          attackBonus: baseValue.toDouble(),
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
        debugPrint('⚔️ 拾取装备: ${loot.equipment!.name}');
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
