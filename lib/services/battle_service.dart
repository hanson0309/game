import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/battle.dart';
import '../models/player.dart';
import 'audio_service.dart';

class BattleService extends ChangeNotifier {
  BattleData? _currentBattle;
  final List<BattleSkill> _playerSkills = [];
  final List<Enemy> _enemyTemplates = [];
  
  // 攻击冷却追踪（攻速系统）
  DateTime _lastPlayerAttackTime = DateTime.now();
  final Map<String, DateTime> _lastEnemyAttackTimes = {}; // enemyId -> lastAttackTime
  
  // 敌人动作回调
  Function(BattleAction)? onEnemyAction;
  
  // 玩家动作回调
  Function(BattleAction)? onPlayerAction;
  
  // 战斗日志回调
  Function(String log)? onBattleLog;
  
  // 战斗胜利回调
  Function()? onBattleWon;
  
  // 战斗结束回调（传递战斗数据）
  Function(BattleData)? onBattleEnd;

  BattleData? get currentBattle => _currentBattle;
  List<BattleSkill> get playerSkills => _playerSkills;
  bool get isInBattle => _currentBattle != null && !_currentBattle!.isBattleOver;

  // 初始化战斗系统
  void initializeBattleSystem() {
    debugPrint('⚔️ 开始初始化战斗系统...');
    _initializePlayerSkills();
    _initializeEnemyTemplates();
    debugPrint('⚔️ 战斗系统初始化完成');
  }

  // 初始化玩家技能
  void _initializePlayerSkills() {
    _playerSkills.addAll([
      // 基础攻击技能
      BattleSkill(
        id: 'basic_attack',
        name: '基础攻击',
        description: '使用武器进行普通攻击',
        type: SkillType.attack,
        damage: 100,
        manaCost: 0,
        accuracy: 0.95,
      ),
      
      // 修仙技能
      BattleSkill(
        id: 'spirit_strike',
        name: '灵气冲击',
        description: '凝聚灵气进行强力攻击',
        type: SkillType.attack,
        damage: 150,
        manaCost: 20,
        cooldown: 2,
        accuracy: 0.9,
      ),
      
      BattleSkill(
        id: 'healing_light',
        name: '回春术',
        description: '使用灵气恢复生命值',
        type: SkillType.heal,
        healing: 80,
        manaCost: 15,
        cooldown: 3,
        accuracy: 1.0,
      ),
      
      BattleSkill(
        id: 'iron_defense',
        name: '金刚护体',
        description: '提升防御力，减少受到的伤害',
        type: SkillType.defense,
        manaCost: 25,
        cooldown: 4,
        accuracy: 1.0,
        effects: ['defense_boost'],
      ),
      
      BattleSkill(
        id: 'lightning_strike',
        name: '雷霆一击',
        description: '召唤雷电进行毁灭性攻击',
        type: SkillType.attack,
        damage: 200,
        manaCost: 35,
        cooldown: 5,
        accuracy: 0.85,
      ),
    ]);
  }

  // 初始化敌人模板
  void _initializeEnemyTemplates() {
    _enemyTemplates.addAll([
      // 低级敌人
      Enemy(
        id: 'wild_wolf',
        name: '野狼',
        description: '凶猛的野生狼群',
        type: EnemyType.beast,
        level: 1,
        maxHealth: 80,
        maxMana: 20,
        attack: 25,
        defense: 10,
        speed: 90, // 攻速 0.9 (约1.1秒攻击一次)
        skillIds: ['bite', 'howl'],
        rewards: {'exp': 15, 'spiritStones': 5},
        dropItems: ['wolf_fang', 'wolf_pelt', 'cloth_boots', 'cloth_gloves', 'bronze_ring'],
      ),
      
      Enemy(
        id: 'forest_goblin',
        name: '森林哥布林',
        description: '狡猾的绿皮小怪物',
        type: EnemyType.demon,
        level: 2,
        maxHealth: 100,
        maxMana: 30,
        attack: 30,
        defense: 15,
        speed: 85, // 攻速 0.85
        skillIds: ['stab', 'poison_dart'],
        rewards: {'exp': 25, 'spiritStones': 8},
        dropItems: ['goblin_dagger', 'poison_sac', 'leather_belt', 'cloth_hat', 'jade_necklace'],
      ),
      
      // 中级敌人
      Enemy(
        id: 'stone_golem',
        name: '石头傀儡',
        description: '由岩石构成的强大守护者',
        type: EnemyType.spirit,
        level: 5,
        maxHealth: 250,
        maxMana: 50,
        attack: 45,
        defense: 35,
        speed: 60, // 攻速 0.6 (慢速坦克)
        skillIds: ['rock_throw', 'stone_armor'],
        rewards: {'exp': 60, 'spiritStones': 20},
        dropItems: ['stone_core', 'earth_crystal', 'iron_gauntlets', 'iron_helmet', 'wind_boots'],
      ),
      
      Enemy(
        id: 'shadow_assassin',
        name: '暗影刺客',
        description: '来自阴影中的致命杀手',
        type: EnemyType.undead,
        level: 7,
        maxHealth: 180,
        maxMana: 80,
        attack: 65,
        defense: 20,
        speed: 110, // 攻速 1.1 (快速刺客)
        skillIds: ['shadow_strike', 'vanish', 'poison_blade'],
        rewards: {'exp': 100, 'spiritStones': 35},
        dropItems: ['shadow_essence', 'cursed_blade', 'spirit_ring', 'ruby_gem', 'power_rune'],
      ),
      
      // 高级敌人
      Enemy(
        id: 'fire_dragon',
        name: '火焰巨龙',
        description: '传说中的强大龙族',
        type: EnemyType.beast,
        level: 15,
        maxHealth: 800,
        maxMana: 200,
        attack: 120,
        defense: 60,
        speed: 80, // 攻速 0.8 (重型龙族)
        skillIds: ['fire_breath', 'dragon_roar', 'flame_shield'],
        rewards: {'exp': 500, 'spiritStones': 200},
        dropItems: ['dragon_scale', 'fire_crystal', 'dragon_heart', 'dragon_ring', 'phoenix_necklace', 'dragon_crown', 'sapphire_gem'],
      ),
    ]);
  }

  // 开始战斗
  BattleData startBattle(Player player, List<String> enemyIds) {
    final enemies = <Enemy>[];
    _lastEnemyAttackTimes.clear();
    _lastPlayerAttackTime = DateTime.now();
    
    for (final enemyId in enemyIds) {
      // 安全查找敌人模板
      Enemy template;
      try {
        template = _enemyTemplates.firstWhere(
          (e) => e.id == enemyId,
        );
      } catch (e) {
        // 找不到指定ID，使用第一个可用模板或创建默认敌人
        if (_enemyTemplates.isNotEmpty) {
          template = _enemyTemplates.first;
        } else {
          // 创建默认敌人（防止空列表崩溃）
          template = Enemy(
            id: 'default_enemy',
            name: '普通怪物',
            description: '一个普通怪物',
            type: EnemyType.beast,
            level: 1,
            maxHealth: 50,
            maxMana: 10,
            attack: 10,
            defense: 5,
            speed: 10,
            skillIds: [],
            rewards: {'exp': 5, 'spiritStones': 2},
            dropItems: [],
          );
        }
      }
      
      // 创建敌人副本，使用唯一ID
      final enemy = Enemy(
        id: '${template.id}_${DateTime.now().millisecondsSinceEpoch}_$enemyId',
        name: template.name,
        description: template.description,
        type: template.type,
        level: template.level,
        maxHealth: template.maxHealth,
        maxMana: template.maxMana,
        attack: template.attack,
        defense: template.defense,
        speed: template.speed,
        skillIds: template.skillIds,
        rewards: template.rewards,
        dropItems: template.dropItems,
        imagePath: template.imagePath,
      );
      enemies.add(enemy);
      _lastEnemyAttackTimes[enemy.id] = DateTime.now();
    }
    
    _currentBattle = BattleData(
      battleId: DateTime.now().millisecondsSinceEpoch.toString(),
      player: player,
      enemies: enemies,
      state: BattleState.playerTurn,
    );
    
    _addBattleLog('战斗开始！');
    _addBattleLog('面对敌人: ${enemies.map((e) => e.name).join(', ')}');
    
    // 只有在用户已经交互过的情况下才播放战斗音乐
    final audioService = AudioService();
    if (audioService.hasUserInteracted) {
      audioService.playBattleMusic();
    }
    audioService.playClickSound();
    
    notifyListeners();
    debugPrint('⚔️ 战斗开始: ${enemies.length} 个敌人');
    
    return _currentBattle!;
  }

  // 执行玩家动作（攻速系统：实时战斗，不限制回合）
  void executePlayerAction(BattleAction action) {
    debugPrint('🎯 executePlayerAction: type=${action.type}, state=${_currentBattle?.state}');
    if (_currentBattle == null) {
      debugPrint('❌ executePlayerAction: _currentBattle is null');
      return;
    }
    // 允许在 preparing 或 playerTurn 状态下攻击（攻速系统实时战斗）
    if (_currentBattle!.state != BattleState.preparing && 
        _currentBattle!.state != BattleState.playerTurn) {
      debugPrint('❌ executePlayerAction: 状态不允许攻击 (state=${_currentBattle!.state})');
      return;
    }
    
    final battle = _currentBattle!;
    final player = battle.player;
    
    switch (action.type) {
      case BattleActionType.attack:
        _executePlayerAttack(player, action.targetId!);
        break;
      case BattleActionType.skill:
        _executePlayerSkill(player, action.skillId!, action.targetId);
        break;
      case BattleActionType.defend:
        _executePlayerDefend(player);
        break;
      case BattleActionType.item:
        _executePlayerItem(player, action.itemId!, action.targetId);
        break;
      case BattleActionType.escape:
        _executePlayerEscape();
        break;
    }
    
    // 检查战斗结果
    if (_checkBattleEnd()) {
      return;
    }
    
    // 攻速系统：不切换回合，保持实时战斗状态
    // 敌人由 MapService._processBattleTurn 根据各自攻速控制
    notifyListeners();
  }

  // 执行玩家攻击
  void _executePlayerAttack(Player player, String targetId) {
    final target = _findEnemyById(targetId);
    if (target == null || !target.isAlive) return;
    
    // 记录攻击时间（攻速系统）
    _recordPlayerAttack();
    
    final damage = _calculateDamage(player.actualAttack.round(), target.actualDefense);
    final actualDamage = target.takeDamage(damage);
    
    _addBattleLog('${player.name} 攻击 ${target.name}，造成 $actualDamage 点伤害');
    
    // 通知界面玩家执行了攻击
    if (onPlayerAction != null) {
      debugPrint('🎬 BattleService: 通知界面玩家攻击，伤害: $actualDamage');
      onPlayerAction!(BattleAction.attack(target.id, damage: actualDamage));
    }
    
    if (!target.isAlive) {
      _addBattleLog('${target.name} 被击败了！');
      AudioService().playVictorySound();
    }
  }

  // 执行玩家技能
  void _executePlayerSkill(Player player, String skillId, String? targetId) {
    final skill = _playerSkills.firstWhere(
      (s) => s.id == skillId,
      orElse: () => _playerSkills.first,
    );
    
    // 检查法力值
    if (player.currentMana < skill.manaCost) {
      _addBattleLog('法力值不足，无法使用 ${skill.name}');
      return;
    }
    
    // 消耗法力值
    player.currentMana -= skill.manaCost;
    
    switch (skill.type) {
      case SkillType.attack:
        if (targetId != null) {
          final target = _findEnemyById(targetId);
          if (target != null && target.isAlive) {
            final damage = _calculateSkillDamage(skill.damage, player.actualAttack.round(), target.actualDefense);
            final actualDamage = target.takeDamage(damage);
            _addBattleLog('${player.name} 使用 ${skill.name}，对 ${target.name} 造成 $actualDamage 点伤害');
            
            // 通知界面玩家使用了攻击技能
            if (onPlayerAction != null) {
              debugPrint('🎬 BattleService: 通知界面玩家使用技能，伤害: $actualDamage');
              onPlayerAction!(BattleAction.skill(skillId, target.id, damage: actualDamage));
            }
            
            if (!target.isAlive) {
              _addBattleLog('${target.name} 被击败了！');
              AudioService().playVictorySound();
            }
          }
        }
        break;
        
      case SkillType.heal:
        final healAmount = player.heal(skill.healing);
        _addBattleLog('${player.name} 使用 ${skill.name}，恢复了 $healAmount 点生命值');
        break;
        
      case SkillType.defense:
        // TODO: 实现防御技能效果
        _addBattleLog('${player.name} 使用 ${skill.name}，提升了防御力');
        break;
        
      default:
        _addBattleLog('${player.name} 使用了 ${skill.name}');
        break;
    }
  }

  // 执行玩家防御
  void _executePlayerDefend(Player player) {
    _addBattleLog('${player.name} 进入防御姿态');
    // TODO: 实现防御效果
  }

  // 执行玩家使用物品
  void _executePlayerItem(Player player, String itemId, String? targetId) {
    _addBattleLog('${player.name} 使用了物品');
    // TODO: 实现物品使用逻辑
  }

  // 执行玩家逃跑
  void _executePlayerEscape() {
    final escapeChance = Random().nextDouble();
    if (escapeChance > 0.3) { // 70%逃跑成功率
      _currentBattle!.state = BattleState.escaped;
      _addBattleLog('成功逃脱了战斗！');
      _endBattle();
    } else {
      _addBattleLog('逃跑失败！');
    }
  }

  // 公共方法：执行单个敌人攻击（用于攻速系统）
  void executeEnemyAction(String enemyId) {
    if (_currentBattle == null) return;
    
    final enemy = _findEnemyById(enemyId);
    if (enemy == null || !enemy.isAlive) return;
    
    final player = _currentBattle!.player;
    if (!player.isAlive) return;
    
    // 记录攻击时间
    _recordEnemyAttack(enemyId);
    
    // 更新技能冷却
    enemy.updateCooldowns();
    
    // AI选择动作
    _executeEnemyAI(enemy, player);
  }

  // 执行敌人回合
  void _executeEnemyTurn() {
    if (_currentBattle == null || _currentBattle!.state != BattleState.enemyTurn) {
      debugPrint('⚔️ 敌人回合执行失败: 战斗状态不正确');
      return;
    }
    
    final battle = _currentBattle!;
    final aliveEnemies = battle.aliveEnemies;
    debugPrint('⚔️ 敌人回合开始，存活敌人数: ${aliveEnemies.length}');
    
    for (final enemy in aliveEnemies) {
      if (!battle.player.isAlive) break;
      
      debugPrint('⚔️ 敌人 ${enemy.name} 开始行动');
      
      // 更新技能冷却
      enemy.updateCooldowns();
      
      // AI选择动作
      _executeEnemyAI(enemy, battle.player);
    }
    
    // 检查战斗结果
    if (_checkBattleEnd()) {
      return;
    }
    
    // 切换回玩家回合
    battle.state = BattleState.playerTurn;
    notifyListeners();
  }

  // 敌人AI逻辑
  void _executeEnemyAI(Enemy enemy, Player player) {
    final random = Random();
    
    // 简单AI：70%概率攻击，30%概率使用技能
    if (random.nextDouble() < 0.7 || enemy.skillIds.isEmpty) {
      // 普通攻击
      final damage = _calculateDamage(enemy.actualAttack, player.actualDefense.round());
      final actualDamage = player.takeDamage(damage);
      _addBattleLog('${enemy.name} 攻击 ${player.name}，造成 $actualDamage 点伤害');
      
      // 通知界面敌人执行了攻击
      if (onEnemyAction != null) {
        debugPrint('🎬 BattleService: 通知界面敌人攻击，伤害: $actualDamage');
        onEnemyAction!(BattleAction.attack(player.name, damage: actualDamage));
      } else {
        debugPrint('🎬 BattleService: 敌人动作回调为空');
      }
    } else {
      // 使用技能
      final availableSkills = enemy.skillIds.where((skillId) => enemy.canUseSkill(skillId)).toList();
      if (availableSkills.isNotEmpty) {
        final skillId = availableSkills[random.nextInt(availableSkills.length)];
        _executeEnemySkill(enemy, skillId, player);
      } else {
        // 没有可用技能，普通攻击
        final damage = _calculateDamage(enemy.actualAttack, player.actualDefense.round());
        final actualDamage = player.takeDamage(damage);
        _addBattleLog('${enemy.name} 攻击 ${player.name}，造成 $actualDamage 点伤害');
        
        // 通知界面敌人执行了攻击
        if (onEnemyAction != null) {
          onEnemyAction!(BattleAction.attack(player.name, damage: actualDamage));
        }
      }
    }
  }

  // 执行敌人技能
  void _executeEnemySkill(Enemy enemy, String skillId, Player player) {
    // 简化的敌人技能系统
    switch (skillId) {
      case 'bite':
        final damage = _calculateDamage(enemy.actualAttack + 10, player.actualDefense.round());
        final actualDamage = player.takeDamage(damage);
        _addBattleLog('${enemy.name} 使用撕咬，对 ${player.name} 造成 $actualDamage 点伤害');
        enemy.setSkillCooldown(skillId, 2);
        
        // 通知界面敌人使用了技能
        if (onEnemyAction != null) {
          onEnemyAction!(BattleAction.skill(skillId, player.name, damage: actualDamage));
        }
        break;
        
      case 'fire_breath':
        final damage = _calculateDamage(enemy.actualAttack * 2, player.actualDefense.round());
        final actualDamage = player.takeDamage(damage);
        _addBattleLog('${enemy.name} 喷出火焰，对 ${player.name} 造成 $actualDamage 点火焰伤害');
        enemy.setSkillCooldown(skillId, 3);
        
        // 通知界面敌人使用了技能
        if (onEnemyAction != null) {
          onEnemyAction!(BattleAction.skill(skillId, player.name, damage: actualDamage));
        }
        break;
        
      default:
        final damage = _calculateDamage(enemy.actualAttack, player.actualDefense.round());
        final actualDamage = player.takeDamage(damage);
        _addBattleLog('${enemy.name} 使用特殊攻击，对 ${player.name} 造成 $actualDamage 点伤害');
        break;
    }
  }

  // 计算伤害 - 使用软上限公式，避免极端数值
  // 公式: damage = attack² / (attack + defense) * randomFactor
  // 特点: 当 attack = defense 时，伤害 ≈ attack/2
  //       当 attack >> defense 时，伤害趋近于 attack（有上限）
  //       当 attack << defense 时，伤害趋近于 attack²/defense（被大幅减免）
  int _calculateDamage(int attack, int defense) {
    // 软上限公式
    final softCapDamage = (attack * attack) / (attack + defense);
    
    // 80%-120%随机波动
    final randomFactor = 0.8 + (Random().nextDouble() * 0.4);
    
    // 确保最小伤害为1，最大伤害不超过攻击力的1.5倍（防止暴击溢出）
    return (softCapDamage * randomFactor).round().clamp(1, (attack * 1.5).round());
  }
  
  // 攻速系统：检查玩家是否可以攻击
  bool canPlayerAttack() {
    if (_currentBattle == null) return false;
    final player = _currentBattle!.player;
    final actualSpeed = player.actualAttackSpeed;
    debugPrint('⚡ canPlayerAttack: actualSpeed=$actualSpeed, base=${player.baseAttackSpeed}');
    if (actualSpeed <= 0) {
      debugPrint('❌ canPlayerAttack: 攻速无效 ($actualSpeed)');
      return false;
    }
    final attackInterval = Duration(milliseconds: (1000 / actualSpeed).round());
    final timeSinceLastAttack = DateTime.now().difference(_lastPlayerAttackTime);
    final canAttack = timeSinceLastAttack >= attackInterval;
    debugPrint('⚡ canPlayerAttack: ${timeSinceLastAttack.inMilliseconds}ms >= ${attackInterval.inMilliseconds}ms ? $canAttack');
    return canAttack;
  }
  
  // 攻速系统：检查敌人是否可以攻击
  bool canEnemyAttack(String enemyId) {
    if (_currentBattle == null) return false;
    final enemy = _findEnemyById(enemyId);
    if (enemy == null || !enemy.isAlive) return false;
    
    // 敌人的攻速基于其 speed 属性（speed = 每秒攻击次数）
    final attackSpeed = enemy.speed / 100; // speed 100 = 1.0攻速
    final attackInterval = Duration(milliseconds: (1000 / attackSpeed).round());
    final lastAttack = _lastEnemyAttackTimes[enemyId];
    if (lastAttack == null) return true;
    
    return DateTime.now().difference(lastAttack) >= attackInterval;
  }
  
  // 记录攻击时间
  void _recordPlayerAttack() {
    _lastPlayerAttackTime = DateTime.now();
  }
  
  void _recordEnemyAttack(String enemyId) {
    _lastEnemyAttackTimes[enemyId] = DateTime.now();
  }

  // 计算技能伤害
  int _calculateSkillDamage(int skillDamage, int attack, int defense) {
    final totalAttack = (attack * 0.5 + skillDamage).round();
    return _calculateDamage(totalAttack, defense);
  }

  // 查找敌人
  Enemy? _findEnemyById(String enemyId) {
    try {
      return _currentBattle!.enemies.firstWhere((e) => e.id == enemyId && e.isAlive);
    } catch (e) {
      return null;
    }
  }

  // 检查战斗结束
  bool _checkBattleEnd() {
    if (_currentBattle == null) return true;
    
    final battle = _currentBattle!;
    
    // 检查胜利
    if (battle.checkVictory()) {
      battle.state = BattleState.victory;
      battle.addLog('战斗胜利！');
      _calculateBattleRewards();
      _endBattle();
      return true;
    }
    
    // 检查失败
    if (battle.checkDefeat()) {
      battle.state = BattleState.defeat;
      battle.addLog('战斗失败...');
      _endBattle();
      return true;
    }
    
    return false;
  }

  // 计算战斗奖励（统一掉落系统）
  void _calculateBattleRewards() {
    if (_currentBattle == null) return;
    
    final battle = _currentBattle!;
    int totalExp = 0;
    int totalSpiritStones = 0;
    final droppedItems = <String>[];
    final droppedMaterials = <String, int>{}; // 材料名称 -> 数量
    
    for (final enemy in battle.enemies) {
      if (!enemy.isAlive) {
        totalExp += enemy.rewards['exp'] ?? 0;
        totalSpiritStones += enemy.rewards['spiritStones'] ?? 0;
        
        // 计算掉落物品
        for (final itemId in enemy.dropItems) {
          if (Random().nextDouble() < 0.3) { // 30%掉落率
            droppedItems.add(itemId);
          }
        }
        
        // 计算材料掉落（从MapService._dropMaterials整合）
        _calculateMaterialDrops(droppedMaterials);
      }
    }
    
    // 应用奖励
    battle.player.addExp(totalExp);
    battle.player.spiritStones += totalSpiritStones;
    
    // 将材料转换为itemsDropped格式（用于兼容性）
    final materialList = <String>[];
    for (final entry in droppedMaterials.entries) {
      for (int i = 0; i < entry.value; i++) {
        materialList.add(entry.key);
      }
    }
    
    battle.result = BattleResult(
      victory: true,
      expGained: totalExp,
      spiritStonesGained: totalSpiritStones,
      itemsDropped: [...droppedItems, ...materialList],
      materialsDropped: droppedMaterials, // 新增：材料掉落映射
    );
    
    battle.addLog('获得 $totalExp 经验值，$totalSpiritStones 灵石');
    if (droppedItems.isNotEmpty) {
      battle.addLog('获得物品: ${droppedItems.join(', ')}');
    }
    if (droppedMaterials.isNotEmpty) {
      for (final entry in droppedMaterials.entries) {
        battle.addLog('获得材料: ${entry.key} x${entry.value}');
      }
    }
  }
  
  // 计算材料掉落（从MapService._dropMaterials迁移）
  void _calculateMaterialDrops(Map<String, int> droppedMaterials) {
    final materials = [
      // 丹药制作材料
      '灵草', '血莲', '蓝晶', 
      // 武器制作材料  
      '铁矿', '钢材', '魔晶'
    ];
    
    // 每个击败的敌人都有机会掉落材料
    // 30%概率掉落材料
    if (Random().nextDouble() < 0.3) {
      final materialName = materials[Random().nextInt(materials.length)];
      final quantity = 1 + Random().nextInt(3); // 1-3个
      
      droppedMaterials[materialName] = (droppedMaterials[materialName] ?? 0) + quantity;
      debugPrint('💎 掉落材料: $materialName x$quantity');
    }
  }

  // 结束战斗
  void _endBattle() {
    if (_currentBattle?.state == BattleState.victory) {
      AudioService().playVictorySound();
      // 调用战斗胜利回调
      onBattleWon?.call();
      debugPrint('🏆 战斗胜利，触发成就和任务更新');
    } else if (_currentBattle?.state == BattleState.defeat) {
      AudioService().playDefeatSound();
    }
    
    // 调用战斗结束回调，传递战斗数据
    if (_currentBattle != null) {
      onBattleEnd?.call(_currentBattle!);
    }
    
    // 战斗结束后恢复游戏音乐（如果用户已交互）
    Future.delayed(const Duration(seconds: 2), () {
      final audioService = AudioService();
      if (audioService.hasUserInteracted) {
        audioService.playGameplayMusic();
        debugPrint('🎵 战斗结束，恢复游戏音乐');
      }
    });
    
    notifyListeners();
    debugPrint('⚔️ 战斗结束: ${_currentBattle?.state}');
  }

  // 获取可战斗的敌人列表
  List<Enemy> getAvailableEnemies(int playerLevel) {
    return _enemyTemplates.where((enemy) {
      final levelDiff = (enemy.level - playerLevel).abs();
      return levelDiff <= 3; // 等级差距不超过3级
    }).toList();
  }

  // 根据区域获取敌人
  List<Enemy> getEnemiesByArea(String areaId) {
    switch (areaId) {
      case 'newbie_village':
        return _enemyTemplates.where((e) => e.level <= 2).toList();
      case 'dark_forest':
        return _enemyTemplates.where((e) => e.level >= 2 && e.level <= 5).toList();
      case 'spirit_cave':
        return _enemyTemplates.where((e) => e.level >= 5 && e.level <= 10).toList();
      case 'ancient_ruins':
        return _enemyTemplates.where((e) => e.level >= 10).toList();
      default:
        return _enemyTemplates.take(3).toList();
    }
  }

  // 清除当前战斗
  void clearBattle() {
    _currentBattle = null;
    // 清除战斗时恢复游戏音乐（如果用户已交互）
    final audioService = AudioService();
    if (audioService.hasUserInteracted) {
      audioService.playGameplayMusic();
      debugPrint('🎵 清除战斗，恢复游戏音乐');
    }
    notifyListeners();
  }
  
  // 添加战斗日志（带回调转发）
  void _addBattleLog(String log) {
    if (_currentBattle == null) return;
    
    // 添加到战斗数据
    _currentBattle!.addLog(log);
    
    // 触发日志回调，让外部（如MapService）可以监听
    onBattleLog?.call(log);
  }

}
