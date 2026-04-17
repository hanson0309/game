import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/player.dart';

// 简单的战斗服务 - 处理玩家与敌人的战斗
class BattleService extends ChangeNotifier {
  // 战斗状态
  bool _isInBattle = false;
  Player? _player;
  List<BattleEnemy> _enemies = [];
  Timer? _battleTick;
  DateTime _playerLastAttackTime = DateTime.now();

  // 回调
  Function(int damage)? onPlayerDamaged;
  Function(String enemyId, int damage)? onEnemyDamaged;
  Function(int exp, int gold)? onBattleWon;
  Function()? onBattleStart;
  Function()? onBattleEnd;

  bool get isInBattle => _isInBattle;
  List<BattleEnemy> get enemies => _enemies;

  // 开始战斗
  void startBattle(Player player, List<String> enemyIds) {
    _player = player;
    _enemies = enemyIds.map((id) => BattleEnemy.create(id)).toList();
    _isInBattle = true;
    _playerLastAttackTime = DateTime.now();

    debugPrint('⚔️ 战斗开始！敌人数量: ${_enemies.length}');
    onBattleStart?.call();

    // 启动战斗循环 (每100ms tick)
    _battleTick = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
    notifyListeners();
  }

  // 战斗tick
  void _tick() {
    if (!_isInBattle || _player == null) return;

    // 玩家攻击
    if (_player!.isAlive && _canPlayerAttack()) {
      final target = _enemies.firstWhere((e) => e.isAlive, orElse: () => _enemies.first);
      if (target.isAlive) {
        _playerAttack(target);
      }
    }

    // 敌人攻击
    for (final enemy in _enemies.where((e) => e.isAlive)) {
      if (enemy.canAttack()) {
        _enemyAttack(enemy);
      }
    }

    // 检查战斗结束
    _checkBattleEnd();
  }

  // 玩家攻击
  void _playerAttack(BattleEnemy enemy) {
    final damage = _calculateDamage(_player!.actualAttack.round(), enemy.defense);
    enemy.takeDamage(damage);
    _playerLastAttackTime = DateTime.now();

    debugPrint('🗡️ 玩家攻击 ${enemy.name}，造成 $damage 伤害');
    onEnemyDamaged?.call(enemy.id, damage);

    if (!enemy.isAlive) {
      debugPrint('💀 ${enemy.name} 被击败！');
    }

    notifyListeners();
  }

  // 敌人攻击
  void _enemyAttack(BattleEnemy enemy) {
    final damage = _calculateDamage(enemy.attack, _player!.actualDefense.round());
    _player!.takeDamage(damage);
    enemy.lastAttackTime = DateTime.now();

    debugPrint('👹 ${enemy.name} 攻击玩家，造成 $damage 伤害');
    onPlayerDamaged?.call(damage);

    notifyListeners();
  }

  // 计算伤害
  int _calculateDamage(int attack, int defense) {
    final baseDamage = attack - (defense * 0.5);
    final random = 0.8 + Random().nextDouble() * 0.4; // 80%-120%
    return (baseDamage * random).round().clamp(1, attack);
  }

  // 玩家是否可以攻击
  bool _canPlayerAttack() {
    if (_player == null) return false;
    final speed = _player!.actualAttackSpeed;
    if (speed <= 0) return false;

    final interval = Duration(milliseconds: (1000 / speed).round());
    return DateTime.now().difference(_playerLastAttackTime) >= interval;
  }

  // 检查战斗结束
  void _checkBattleEnd() {
    if (!_isInBattle) return;

    // 胜利
    if (_enemies.every((e) => !e.isAlive)) {
      _endBattle(victory: true);
      return;
    }

    // 失败
    if (_player != null && !_player!.isAlive) {
      _endBattle(victory: false);
      return;
    }
  }

  // 结束战斗
  void _endBattle({required bool victory}) {
    _battleTick?.cancel();
    _battleTick = null;
    _isInBattle = false;

    if (victory) {
      final exp = _enemies.fold(0, (sum, e) => sum + e.level * 15);
      final gold = _enemies.fold(0, (sum, e) => sum + e.level * 5);

      _player?.addExp(exp);
      _player?.spiritStones += gold;

      debugPrint('🎉 战斗胜利！获得 $exp 经验，$gold 灵石');
      onBattleWon?.call(exp, gold);
    } else {
      debugPrint('💀 战斗失败...');
    }

    onBattleEnd?.call();
    _enemies.clear();
    notifyListeners();
  }

  // 清除战斗
  void clearBattle() {
    _battleTick?.cancel();
    _battleTick = null;
    _isInBattle = false;
    _enemies.clear();
    _player = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _battleTick?.cancel();
    super.dispose();
  }
}

// 战斗敌人类
class BattleEnemy {
  final String id;
  final String name;
  final int level;
  final int maxHealth;
  final int attack;
  final int defense;
  final double attackSpeed;

  int currentHealth;
  DateTime lastAttackTime;

  BattleEnemy({
    required this.id,
    required this.name,
    required this.level,
    required this.maxHealth,
    required this.attack,
    required this.defense,
    required this.attackSpeed,
  }) : currentHealth = maxHealth,
       lastAttackTime = DateTime.now();

  bool get isAlive => currentHealth > 0;
  double get healthPercent => currentHealth / maxHealth;

  void takeDamage(int damage) {
    currentHealth = (currentHealth - damage).clamp(0, maxHealth);
  }

  bool canAttack() {
    final interval = Duration(milliseconds: (1000 / attackSpeed).round());
    return DateTime.now().difference(lastAttackTime) >= interval;
  }

  // 创建敌人
  static BattleEnemy create(String templateId) {
    final templates = {
      'wild_wolf': {'name': '野狼', 'level': 1, 'hp': 80, 'atk': 25, 'def': 10, 'spd': 0.9},
      'forest_goblin': {'name': '森林哥布林', 'level': 2, 'hp': 100, 'atk': 30, 'def': 15, 'spd': 0.85},
      'stone_golem': {'name': '石头傀儡', 'level': 5, 'hp': 250, 'atk': 45, 'def': 35, 'spd': 0.6},
      'shadow_assassin': {'name': '暗影刺客', 'level': 7, 'hp': 180, 'atk': 65, 'def': 20, 'spd': 1.1},
      'fire_dragon': {'name': '火焰巨龙', 'level': 15, 'hp': 800, 'atk': 120, 'def': 60, 'spd': 0.8},
    };

    final template = templates[templateId] ?? templates['wild_wolf']!;
    final timestamp = DateTime.now().millisecondsSinceEpoch;

    return BattleEnemy(
      id: '${templateId}_$timestamp',
      name: template['name'] as String,
      level: template['level'] as int,
      maxHealth: template['hp'] as int,
      attack: template['atk'] as int,
      defense: template['def'] as int,
      attackSpeed: template['spd'] as double,
    );
  }
}
