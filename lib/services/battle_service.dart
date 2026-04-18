import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/enemy.dart';
import '../models/player.dart';

class BattleService extends ChangeNotifier {
  BattleState? _currentBattle;
  Player? _player;
  Timer? _enemyTurnTimer;
  final Random _random = Random();
  bool _hitEffectActive = false;
  String _hitTarget = '';

  BattleState? get currentBattle => _currentBattle;
  bool get isInBattle => _currentBattle != null;
  bool get hitEffectActive => _hitEffectActive;
  String get hitTarget => _hitTarget;

  void setPlayer(Player player) {
    _player = player;
  }

  void startBattle(Enemy enemy, Player player) {
    if (kDebugMode) {
      print('[BattleService] 开始战斗: ${enemy.name}');
    }
    _player = player;
    _currentBattle = BattleState(
      enemy: enemy,
      enemyCurrentHealth: enemy.baseHealth,
      enemyCurrentMana: enemy.baseMana,
      playerCurrentHealth: player.currentHealth,
      playerCurrentMana: player.currentMana,
      isPlayerTurn: true,
    );
    _currentBattle!.addLog('遭遇 ${enemy.name}！战斗开始！');
    notifyListeners();
  }

  Future<void> playerAttack() async {
    if (_currentBattle == null || !_currentBattle!.isPlayerTurn || _currentBattle!.isBattleOver) {
      return;
    }

    final damage = _calculateDamage(
      _player!.actualAttack,
      _currentBattle!.enemy.baseDefense,
      _player!.level,
      _currentBattle!.enemy.level,
    );

    _currentBattle!.enemyCurrentHealth -= damage;
    _currentBattle!.addLog('你对 ${_currentBattle!.enemy.name} 造成了 ${damage.toStringAsFixed(1)} 点伤害');

    _triggerHitEffect('enemy');

    if (_currentBattle!.isEnemyDefeated) {
      await _handleVictory();
      return;
    }

    _currentBattle!.nextTurn();
    notifyListeners();

    _scheduleEnemyTurn();
  }

  Future<void> playerUseSkill(String skillId) async {
    if (_currentBattle == null || !_currentBattle!.isPlayerTurn || _currentBattle!.isBattleOver) {
      return;
    }

    final learnedTech = _player!.learnedTechniques.firstWhere(
      (t) => t.techniqueId == skillId,
      orElse: () => _player!.learnedTechniques.first,
    );

    final skill = learnedTech.technique;
    if (skill == null) return;

    final manaCost = skill.getEffectAtLevel('mana_cost', learnedTech.level);
    if (_currentBattle!.playerCurrentMana < manaCost) {
      _currentBattle!.addLog('灵力不足！');
      notifyListeners();
      return;
    }

    _currentBattle!.playerCurrentMana -= manaCost;

    final damageMultiplier = skill.getEffectAtLevel('damage_multiplier', learnedTech.level);
    final baseDamage = _player!.actualAttack * damageMultiplier;
    final damage = _calculateDamage(
      baseDamage,
      _currentBattle!.enemy.baseDefense,
      _player!.level,
      _currentBattle!.enemy.level,
    );

    _currentBattle!.enemyCurrentHealth -= damage;
    _currentBattle!.addLog('你使用 ${skill.name} 对 ${_currentBattle!.enemy.name} 造成了 ${damage.toStringAsFixed(1)} 点伤害');

    _triggerHitEffect('enemy');

    if (_currentBattle!.isEnemyDefeated) {
      await _handleVictory();
      return;
    }

    _currentBattle!.nextTurn();
    notifyListeners();

    _scheduleEnemyTurn();
  }

  void _scheduleEnemyTurn() {
    _enemyTurnTimer?.cancel();
    // 减少敌人回合延迟到800ms，让战斗更流畅
    _enemyTurnTimer = Timer(const Duration(milliseconds: 800), () {
      _executeEnemyTurn();
    });
  }

  void _executeEnemyTurn() {
    if (_currentBattle == null || _currentBattle!.isPlayerTurn || _currentBattle!.isBattleOver) {
      return;
    }

    final useSkill = _currentBattle!.enemy.skills.isNotEmpty &&
                     _random.nextDouble() < 0.4 &&
                     _currentBattle!.enemyCurrentMana >= 20;

    if (useSkill) {
      final skillName = _currentBattle!.enemy.skills[_random.nextInt(_currentBattle!.enemy.skills.length)];
      final damage = _calculateDamage(
        _currentBattle!.enemy.baseAttack * 1.5,
        _player!.actualDefense,
        _currentBattle!.enemy.level,
        _player!.level,
      );

      _currentBattle!.enemyCurrentMana -= 20;
      _currentBattle!.playerCurrentHealth -= damage;
      _currentBattle!.addLog('${_currentBattle!.enemy.name} 使用 $skillName 对你造成了 ${damage.toStringAsFixed(1)} 点伤害');

      _triggerHitEffect('player');
    } else {
      final damage = _calculateDamage(
        _currentBattle!.enemy.baseAttack,
        _player!.actualDefense,
        _currentBattle!.enemy.level,
        _player!.level,
      );

      _currentBattle!.playerCurrentHealth -= damage;
      _currentBattle!.addLog('${_currentBattle!.enemy.name} 攻击了你，造成 ${damage.toStringAsFixed(1)} 点伤害');

      _triggerHitEffect('player');
    }

    if (_currentBattle!.isPlayerDefeated) {
      _handleDefeat();
      return;
    }

    _currentBattle!.nextTurn();
    notifyListeners();
  }

  double _calculateDamage(double attack, double defense, int attackerLevel, int defenderLevel) {
    final levelDiff = attackerLevel - defenderLevel;
    final levelMultiplier = 1.0 + (levelDiff * 0.1);
    final baseDamage = (attack - defense * 0.5).clamp(attack * 0.1, attack * 2);
    final finalDamage = baseDamage * levelMultiplier * (0.9 + _random.nextDouble() * 0.2);
    return finalDamage.clamp(1, double.infinity);
  }

  Future<void> _handleVictory() async {
    if (_currentBattle == null || _player == null) return;

    final enemy = _currentBattle!.enemy;
    _currentBattle!.addLog('你击败了 ${enemy.name}！');

    _player!.addExp(enemy.expReward);
    _player!.spiritStones += enemy.spiritStoneReward;

    final droppedItems = <String>[];
    enemy.dropRates.forEach((itemId, dropRate) {
      if (_random.nextDouble() < dropRate) {
        droppedItems.add(itemId);
      }
    });

    if (droppedItems.isNotEmpty) {
      _currentBattle!.addLog('获得物品: ${droppedItems.join(", ")}');
    }

    _currentBattle!.addLog('获得 ${enemy.expReward} 经验值和 ${enemy.spiritStoneReward} 灵石');

    if (kDebugMode) {
      print('[BattleService] 战斗胜利 - 击败: ${enemy.name}');
    }

    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));
    endBattle();
  }

  void _handleDefeat() {
    if (_currentBattle == null) return;

    _currentBattle!.addLog('你被击败了...');
    _currentBattle!.playerCurrentHealth = 0;

    notifyListeners();

    Future.delayed(const Duration(seconds: 2), () {
      endBattle();
      if (_player != null) {
        _player!.currentHealth = _player!.actualMaxHealth * 0.1;
      }
    });
  }

  void endBattle() {
    if (kDebugMode) {
      print('[BattleService] 战斗结束');
    }
    _enemyTurnTimer?.cancel();
    _currentBattle = null;
    _hitEffectActive = false;
    _hitTarget = '';
    notifyListeners();
  }

  void _triggerHitEffect(String target) {
    _hitEffectActive = true;
    _hitTarget = target;
    notifyListeners();

    Timer(const Duration(milliseconds: 200), () {
      _hitEffectActive = false;
      _hitTarget = '';
      notifyListeners();
    });
  }

  Future<void> playerFlee() async {
    if (_currentBattle == null || !_currentBattle!.isPlayerTurn) return;

    final fleeChance = 0.5 + (_player!.level - _currentBattle!.enemy.level) * 0.1;
    if (_random.nextDouble() < fleeChance.clamp(0.3, 0.9)) {
      _currentBattle!.addLog('你成功逃跑了！');
      notifyListeners();
      await Future.delayed(const Duration(seconds: 1));
      endBattle();
    } else {
      _currentBattle!.addLog('逃跑失败！');
      _currentBattle!.nextTurn();
      notifyListeners();
      _scheduleEnemyTurn();
    }
  }

  @override
  void dispose() {
    _enemyTurnTimer?.cancel();
    super.dispose();
  }
}
