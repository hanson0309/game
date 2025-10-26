import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'cultivation_realm.dart';
import 'technique.dart';

part 'player.g.dart';

@JsonSerializable()
class Player {
  String name;
  int level;
  int currentLayer;  // 当前境界的层数（1开始）
  int currentExp;
  int totalExp;
  
  // 基础属性
  double baseAttack;
  double baseDefense;
  double baseHealth;
  double baseMana;
  
  // 当前状态
  double currentHealth;
  double currentMana;
  
  // 修炼相关
  bool isAutoTraining;
  DateTime? lastTrainingTime;
  
  // 灵石和资源
  int spiritStones;
  int cultivationPoints;
  
  // 功法系统
  List<LearnedTechnique> learnedTechniques;
  

  Player({
    required this.name,
    this.level = 0,
    this.currentLayer = 1,
    this.currentExp = 0,
    this.totalExp = 0,
    this.baseAttack = 10.0,
    this.baseDefense = 8.0,
    this.baseHealth = 100.0,
    this.baseMana = 50.0,
    double? currentHealth,
    double? currentMana,
    this.isAutoTraining = false,
    this.lastTrainingTime,
    this.spiritStones = 1000,
    this.cultivationPoints = 0,
    List<LearnedTechnique>? learnedTechniques,
  }) : currentHealth = currentHealth ?? baseHealth * CultivationRealm.getRealmByLevel(level).attributeMultipliers['health']!,
       currentMana = currentMana ?? baseMana * CultivationRealm.getRealmByLevel(level).attributeMultipliers['mana']!,
       learnedTechniques = learnedTechniques ?? [];

  factory Player.fromJson(Map<String, dynamic> json) => _$PlayerFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerToJson(this);

  // 获取当前境界
  CultivationRealm get currentRealm => CultivationRealm.getRealmByLevel(level);

  // 获取完整境界名称（包含层数）
  String get fullRealmName => currentRealm.getLayerName(currentLayer);

  // 获取下一境界
  CultivationRealm? get nextRealm {
    if (level + 1 < CultivationRealm.realms.length) {
      return CultivationRealm.getRealmByLevel(level + 1);
    }
    return null;
  }
  
  // 获取当前层需要的经验
  int get expForCurrentLayer => currentRealm.expPerLayer;
  
  // 获取当前境界剩余层数
  int get remainingLayers => currentRealm.layers - currentLayer;

  // 计算实际属性（基础属性 * 境界加成 * 功法加成）
  double get actualAttack {
    double base = baseAttack * currentRealm.attributeMultipliers['attack']!;
    return base;
  }
  
  double get actualDefense {
    double base = baseDefense * currentRealm.attributeMultipliers['defense']! * defenseMultiplier;
    return base;
  }
  
  double get actualMaxHealth {
    double base = baseHealth * currentRealm.attributeMultipliers['health']! * healthMultiplier;
    return base;
  }
  
  double get actualMaxMana {
    double base = baseMana * currentRealm.attributeMultipliers['mana']!;
    return base;
  }

  // 获取当前境界升级所需经验
  int get expToNextLevel {
    if (nextRealm == null) return 0;
    return currentRealm.maxExp - currentExp;
  }

  // 获取当前层的升级进度百分比
  double get levelProgress {
    if (expForCurrentLayer == 0) return 1.0;
    return (currentExp / expForCurrentLayer).clamp(0.0, 1.0);
  }
  
  // 获取整个境界的进度百分比（用于统计）
  double get realmProgress {
    if (currentRealm.maxExp == 0) return 1.0;
    final totalExpInRealm = (currentLayer - 1) * expForCurrentLayer + currentExp;
    final totalExpNeeded = currentRealm.layers * expForCurrentLayer;
    return (totalExpInRealm / totalExpNeeded).clamp(0.0, 1.0);
  }

  // 添加经验值
  bool addExp(int exp) {
    currentExp += exp;
    totalExp += exp;
    
    // 检查是否可以突破层数或境界
    bool hasBreakthrough = false;
    
    // 循环检查是否可以连续突破
    while (true) {
      // 先检查是否可以突破当前层
      if (currentLayer < currentRealm.layers && currentExp >= expForCurrentLayer) {
        currentExp -= expForCurrentLayer;
        currentLayer++;
        hasBreakthrough = true;
        debugPrint('✨ 小境界突破！${fullRealmName}');
        continue;
      }
      
      // 如果已经是当前境界的最高层，检查是否可以突破到下一境界
      if (currentLayer >= currentRealm.layers && currentExp >= currentRealm.maxExp && nextRealm != null) {
        currentExp -= currentRealm.maxExp;
        level++;
        currentLayer = 1;  // 重置为新境界的第一层
        hasBreakthrough = true;
        debugPrint('🎉 境界突破！等级提升至 $level - ${fullRealmName}');
        continue;
      }
      
      // 没有更多突破，退出循环
      break;
    }
    
    return hasBreakthrough;
  }

  // 境界突破（保留向后兼容）
  bool levelUp() {
    if (nextRealm == null) return false;
    if (currentLayer < currentRealm.layers) return false;  // 必须先突破完所有层
    
    currentExp -= currentRealm.maxExp;
    level++;
    currentLayer = 1;
    
    debugPrint('🎉 境界突破！等级提升至 $level - ${fullRealmName}');
    
    return true;
  }

  // 修炼获得经验
  int trainOnce() {
    final baseExpGain = 10 + (level * 5);
    final expGain = (baseExpGain * (1 + (spiritStones > 0 ? 0.1 : 0))).round();
    
    // 消耗灵石提升修炼效率（20%概率消耗）
    if (spiritStones > 0 && expGain > baseExpGain) {
      final random = DateTime.now().millisecond % 100;
      if (random < 20) { // 20%概率消耗灵石
        spiritStones--;
      }
    }
    
    addExp(expGain);
    cultivationPoints += 1;
    lastTrainingTime = DateTime.now();
    
    // 修炼时有小概率获得灵石（5%概率）
    final gainRandom = DateTime.now().microsecond % 100;
    if (gainRandom < 5) {
      spiritStones += 1;
    }
    
    return expGain;
  }

  // 恢复生命值
  void restoreHealth(double amount) {
    currentHealth = (currentHealth + amount).clamp(0, actualMaxHealth);
  }

  // 恢复法力值
  void restoreMana(double amount) {
    currentMana = (currentMana + amount).clamp(0, actualMaxMana);
  }

  // 消耗法力值
  bool consumeMana(double amount) {
    if (currentMana >= amount) {
      currentMana -= amount;
      return true;
    }
    return false;
  }

  // 受到伤害
  int takeDamage(int damage) {
    final actualDamage = (damage - actualDefense * 0.1).clamp(1, damage).round();
    currentHealth = (currentHealth - actualDamage).clamp(0, actualMaxHealth);
    return actualDamage;
  }

  // 战斗相关属性
  bool get isAlive => currentHealth > 0;

  // 恢复生命值（战斗用）
  int heal(int amount) {
    final oldHealth = currentHealth;
    currentHealth = (currentHealth + amount).clamp(0, actualMaxHealth);
    return (currentHealth - oldHealth).round();
  }

  // 功法相关方法
  
  // 学习功法
  bool learnTechnique(String techniqueId, {bool skipCostCheck = false}) {
    // 检查是否已经学会
    if (hasLearnedTechnique(techniqueId)) return false;
    
    final technique = Technique.getTechniqueById(techniqueId);
    if (technique == null) return false;
    
    // 如果不跳过费用检查，则检查是否有足够的修炼点
    if (!skipCostCheck) {
      if (cultivationPoints < technique.baseCost) return false;
      cultivationPoints -= technique.baseCost;
    }
    
    learnedTechniques.add(LearnedTechnique(techniqueId: techniqueId));
    return true;
  }
  
  // 检查是否已学会功法
  bool hasLearnedTechnique(String techniqueId) {
    return learnedTechniques.any((lt) => lt.techniqueId == techniqueId);
  }
  
  // 获取已学会的功法
  LearnedTechnique? getLearnedTechnique(String techniqueId) {
    try {
      return learnedTechniques.firstWhere((lt) => lt.techniqueId == techniqueId);
    } catch (e) {
      return null;
    }
  }
  
  // 升级功法
  bool upgradeTechnique(String techniqueId) {
    final learnedTech = getLearnedTechnique(techniqueId);
    if (learnedTech == null) return false;
    
    final technique = learnedTech.technique;
    if (technique == null || learnedTech.level >= technique.maxLevel) return false;
    
    final upgradeCost = technique.baseCost * (technique.levelCostMultiplier * learnedTech.level);
    if (cultivationPoints < upgradeCost) return false;
    
    cultivationPoints -= upgradeCost;
    learnedTech.level++;
    return true;
  }
  
  // 获取修炼效率加成
  double get cultivationSpeedMultiplier {
    double multiplier = 1.0;
    for (final learnedTech in learnedTechniques) {
      final technique = learnedTech.technique;
      if (technique?.type == TechniqueType.cultivation) {
        final effects = learnedTech.getCurrentEffects();
        multiplier *= effects['cultivation_speed'] ?? 1.0;
      }
    }
    return multiplier;
  }
  
  // 获取经验加成
  double get expBonusMultiplier {
    double bonus = 0.0;
    for (final learnedTech in learnedTechniques) {
      final technique = learnedTech.technique;
      if (technique?.type == TechniqueType.cultivation) {
        final effects = learnedTech.getCurrentEffects();
        bonus += effects['exp_bonus'] ?? 0.0;
      }
    }
    return 1.0 + bonus;
  }
  
  // 获取法力恢复加成
  double get manaRegenMultiplier {
    double multiplier = 1.0;
    for (final learnedTech in learnedTechniques) {
      final effects = learnedTech.getCurrentEffects();
      multiplier *= effects['mana_regen'] ?? 1.0;
    }
    return multiplier;
  }
  
  // 获取生命恢复加成
  double get healthRegenMultiplier {
    double multiplier = 1.0;
    for (final learnedTech in learnedTechniques) {
      final effects = learnedTech.getCurrentEffects();
      multiplier *= effects['health_regen'] ?? 1.0;
    }
    return multiplier;
  }
  
  // 获取防御加成
  double get defenseMultiplier {
    double multiplier = 1.0;
    for (final learnedTech in learnedTechniques) {
      final effects = learnedTech.getCurrentEffects();
      multiplier *= effects['defense_multiplier'] ?? 1.0;
    }
    return multiplier;
  }
  
  // 获取生命值加成
  double get healthMultiplier {
    double multiplier = 1.0;
    for (final learnedTech in learnedTechniques) {
      final effects = learnedTech.getCurrentEffects();
      multiplier *= effects['health_multiplier'] ?? 1.0;
    }
    return multiplier;
  }

  // 获取总战力
  int get totalPower {
    double power = actualAttack + actualDefense + (actualMaxHealth / 10) + (actualMaxMana / 5);
    return power.round();
  }
  
  // 获取暴击率
  double get criticalRate {
    return 0.0;
  }
  
  // 获取暴击伤害
  double get criticalDamage {
    return 0.0;
  }
  
  // 获取技能伤害加成
  double get skillDamageBonus {
    return 0.0;
  }
  
  // 获取伤害减免
  double get damageReduction {
    return 0.0;
  }
  
  // 获取闪避率
  double get dodgeRate {
    return 0.0;
  }
}
