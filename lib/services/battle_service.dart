import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/enemy.dart';
import '../models/player.dart';
import '../l10n/app_localizations.dart';
import '../utils/model_localizations.dart';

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

  void startBattle(Enemy enemy, Player player, AppLocalizations l10n) {
    if (kDebugMode) {
      print('[BattleService] 开始战斗: ${enemy.getName(l10n)}');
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
    _currentBattle!.addLog('遭遇 ${enemy.getName(l10n)}！战斗开始！');
    notifyListeners();
  }

  Future<void> playerAttack(AppLocalizations l10n) async {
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
    _currentBattle!.addLog('你对 ${_currentBattle!.enemy.getName(l10n)} 造成了 ${damage.toStringAsFixed(1)} 点伤害');

    _triggerHitEffect('enemy');

    if (_currentBattle!.isEnemyDefeated) {
      await _handleVictory(l10n);
      return;
    }

    _currentBattle!.nextTurn();
    notifyListeners();

    _scheduleEnemyTurn(l10n);
  }

  Future<void> playerUseSkill(String skillId, AppLocalizations l10n) async {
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
    _currentBattle!.addLog('你使用 ${skill.name} 对 ${_currentBattle!.enemy.getName(l10n)} 造成了 ${damage.toStringAsFixed(1)} 点伤害');

    _triggerHitEffect('enemy');

    if (_currentBattle!.isEnemyDefeated) {
      await _handleVictory(l10n);
      return;
    }

    _currentBattle!.nextTurn();
    notifyListeners();

    _scheduleEnemyTurn(l10n);
  }

  void _scheduleEnemyTurn(AppLocalizations l10n) {
    _enemyTurnTimer?.cancel();
    // 减少敌人回合延迟到800ms，让战斗更流畅
    _enemyTurnTimer = Timer(const Duration(milliseconds: 800), () {
      _executeEnemyTurn(l10n);
    });
  }

  void _executeEnemyTurn(AppLocalizations l10n) {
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
      _currentBattle!.addLog('${_currentBattle!.enemy.getName(l10n)} 使用 $skillName 对你造成了 ${damage.toStringAsFixed(1)} 点伤害');

      _triggerHitEffect('player');
    } else {
      final damage = _calculateDamage(
        _currentBattle!.enemy.baseAttack,
        _player!.actualDefense,
        _currentBattle!.enemy.level,
        _player!.level,
      );

      _currentBattle!.playerCurrentHealth -= damage;
      _currentBattle!.addLog('${_currentBattle!.enemy.getName(l10n)} 攻击了你，造成 ${damage.toStringAsFixed(1)} 点伤害');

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

  Future<void> _handleVictory(AppLocalizations l10n) async {
    if (_currentBattle == null || _player == null) return;

    final enemy = _currentBattle!.enemy;
    _currentBattle!.addLog('你击败了 ${enemy.getName(l10n)}！');

    final droppedItems = <String>[];
    final rewards = <String>[];

    // 灵石固定掉落
    _player!.spiritStones += enemy.spiritStoneReward;
    rewards.add('${enemy.spiritStoneReward} 灵石');

    // 材料掉落 (60-80%概率)
    final materialDropChance = 0.6 + _random.nextDouble() * 0.2;
    if (_random.nextDouble() < materialDropChance) {
      final materials = _getMaterialsByEnemyType(enemy.type, enemy.level);
      if (materials.isNotEmpty) {
        final material = materials[_random.nextInt(materials.length)];
        droppedItems.add(material);
        _player!.addMaterial(material, 1); // 添加材料到玩家背包
      }
    }

    // 装备掉落 (使用原有的dropRates)
    enemy.dropRates.forEach((itemId, dropRate) {
      if (_random.nextDouble() < dropRate) {
        droppedItems.add(itemId);
      }
    });

    // 经验丹掉落 (10-20%概率，根据敌人等级)
    final expPillChance = 0.1 + (enemy.level * 0.025);
    if (_random.nextDouble() < expPillChance) {
      final expPillType = _getExpPillByLevel(enemy.level);
      droppedItems.add(expPillType);
      final expAmount = _getExpPillValue(expPillType);
      _player!.addExp(expAmount);
      rewards.add('$expAmount 经验值');
    }

    if (droppedItems.isNotEmpty) {
      _currentBattle!.addLog('获得物品: ${droppedItems.join(", ")}');
    }

    _currentBattle!.addLog('获得 ${rewards.join("、")}');

    if (kDebugMode) {
      print('[BattleService] 战斗胜利 - 击败: ${enemy.getName(l10n)}');
    }

    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));
    endBattle();
  }

  List<String> _getMaterialsByEnemyType(EnemyType type, int level) {
    switch (type) {
      case EnemyType.beast:
        return level <= 1 ? ['beast_hide', 'beast_bone', 'beast_fang'] : ['beast_blood', 'beast_core', 'beast_hide'];
      case EnemyType.demon:
        return ['magic_crystal', 'demon_core', 'shadow_essence'];
      case EnemyType.cultivator:
        return ['spirit_herbs', 'pill_fragment', 'technique_fragment'];
      case EnemyType.spirit:
        return ['spirit_stone_fragment', 'elemental_essence', 'soul_crystal'];
    }
  }

  String _getExpPillByLevel(int level) {
    if (level <= 1) return '小还丹';
    if (level <= 2) return '中还丹';
    if (level <= 3) return '大还丹';
    return '极品还丹';
  }

  int _getExpPillValue(String pillType) {
    switch (pillType) {
      case '小还丹': return 10;
      case '中还丹': return 30;
      case '大还丹': return 100;
      case '极品还丹': return 300;
      default: return 10;
    }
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

  Future<void> playerFlee(AppLocalizations l10n) async {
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
      _scheduleEnemyTurn(l10n);
    }
  }

  @override
  void dispose() {
    _enemyTurnTimer?.cancel();
    super.dispose();
  }
}
