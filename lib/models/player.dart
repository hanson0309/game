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
  double baseAttackSpeed; // 攻击速度（每秒攻击次数）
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

  // 材料背包
  Map<String, int> materials; // 材料ID -> 数量

  // 功法系统
  List<LearnedTechnique> learnedTechniques;

  // 已学习的技能ID列表
  List<String> learnedSkills;
  
  // 成就统计数据
  int totalLayersBroken;      // 累计突破的层数
  int shopPurchaseCount;       // 商店购买次数
  int itemUseCount;            // 道具使用次数
  int maxSpiritStones;         // 历史最高灵石数
  int cultivationCount;        // 累计修炼次数
  

  Player({
    required this.name,
    this.level = 0,
    this.currentLayer = 1,
    this.currentExp = 0,
    this.totalExp = 0,
    this.baseAttack = 10.0,
    this.baseDefense = 8.0,
    this.baseAttackSpeed = 1.0, // 基础攻速：每秒1次攻击
    this.baseHealth = 100.0,
    this.baseMana = 50.0,
    double? currentHealth,
    double? currentMana,
    this.isAutoTraining = false,
    this.lastTrainingTime,
    this.spiritStones = 1000,
    this.cultivationPoints = 0,
    Map<String, int>? materials,
    List<LearnedTechnique>? learnedTechniques,
    List<String>? learnedSkills,
    this.totalLayersBroken = 0,
    this.shopPurchaseCount = 0,
    this.itemUseCount = 0,
    this.maxSpiritStones = 0,
    this.cultivationCount = 0,
  }) : currentHealth = currentHealth ?? baseHealth * CultivationRealm.getRealmByLevel(level).attributeMultipliers['health']!,
       currentMana = currentMana ?? baseMana * CultivationRealm.getRealmByLevel(level).attributeMultipliers['mana']!,
       materials = materials ?? {},
       learnedTechniques = learnedTechniques ?? [],
       learnedSkills = learnedSkills ?? [];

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
  
  // 获取当前层需要的经验（动态计算，每层递增）
  int get expForCurrentLayer {
    // 每个境界的基础经验值（第一层）
    int baseExp;
    
    // 根据境界等级设置基础经验
    switch (level) {
      case 0: // 凡人
        baseExp = 100;
        break;
      case 1: // 练气期
        baseExp = 250;
        break;
      case 2: // 筑基期
        baseExp = 500;
        break;
      case 3: // 金丹期
        baseExp = 1000;
        break;
      case 4: // 元婴期
        baseExp = 2000;
        break;
      case 5: // 化神期
        baseExp = 4000;
        break;
      case 6: // 炼虚期
        baseExp = 8000;
        break;
      case 7: // 合体期
        baseExp = 16000;
        break;
      case 8: // 大乘期
        baseExp = 32000;
        break;
      case 9: // 渡劫期
        baseExp = 64000;
        break;
      case 10: // 飞升期
        baseExp = 128000;
        break;
      case 11: // 真仙
        baseExp = 256000;
        break;
      case 12: // 玄仙
        baseExp = 512000;
        break;
      case 13: // 金仙
        baseExp = 1024000;
        break;
      case 14: // 太乙真仙
        baseExp = 2048000;
        break;
      case 15: // 大罗金仙
        baseExp = 4096000;
        break;
      case 16: // 神君
        baseExp = 8192000;
        break;
      case 17: // 真神
        baseExp = 16384000;
        break;
      case 18: // 主神
        baseExp = 32768000;
        break;
      case 19: // 至高神
        baseExp = 65536000;
        break;
      case 20: // 混元道祖
        baseExp = 131072000;
        break;
      case 21: // 太初圣尊
        baseExp = 262144000;
        break;
      case 22: // 无上天尊
        baseExp = 524288000;
        break;
      case 23: // 永恒主宰
        baseExp = 1048576000;
        break;
      default:
        baseExp = 100;
    }
    
    // 每层递增50%（第1层=baseExp, 第2层=baseExp*1.5, 第3层=baseExp*2.0...）
    return (baseExp * (1.0 + (currentLayer - 1) * 0.5)).round();
  }
  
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
  
  double get actualAttackSpeed {
    // 基础攻速 * 境界加成 * 装备/功法加成
    // 注意：境界可能没有speed属性，使用默认值1.0
    double speedMultiplier = currentRealm.attributeMultipliers['speed'] ?? 1.0;
    double base = baseAttackSpeed * speedMultiplier;
    return base * attackSpeedMultiplier;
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
        totalLayersBroken++;  // 累计层数突破
        hasBreakthrough = true;
        debugPrint('✨ 小境界突破！${fullRealmName} (累计突破${totalLayersBroken}层)');
        continue;
      }
      
      // 如果已经是当前境界的最高层，检查是否可以突破到下一境界
      // 突破到下一境界只需要再积累一层的经验
      if (currentLayer >= currentRealm.layers && currentExp >= expForCurrentLayer && nextRealm != null) {
        currentExp -= expForCurrentLayer;
        level++;
        currentLayer = 1;  // 重置为新境界的第一层
        totalLayersBroken++;  // 累计层数突破（境界突破也算一层）
        hasBreakthrough = true;
        debugPrint('🎉 境界突破！等级提升至 $level - ${fullRealmName}');
        continue;
      }
      
      // 没有更多突破，退出循环
      break;
    }
    
    // 更新历史最高灵石数
    if (spiritStones > maxSpiritStones) {
      maxSpiritStones = spiritStones;
    }
    
    return hasBreakthrough;
  }

  // 境界突破（保留向后兼容）
  bool levelUp() {
    if (nextRealm == null) return false;
    if (currentLayer < currentRealm.layers) return false;  // 必须先突破完所有层
    
    currentExp -= expForCurrentLayer;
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

    // 映射功法ID到技能ID（所有类型的功法都可能对应战斗技能）
    _addSkillFromTechnique(techniqueId);

    return true;
  }

  // 从功法ID添加对应的战斗技能
  void _addSkillFromTechnique(String techniqueId) {
    String? skillId;
    switch (techniqueId) {
      case 'qi_gathering':
        skillId = 'thunder_breath'; // 聚气诀 -> 聚气诀战斗技能
        break;
      case 'spirit_strike':
        skillId = 'spirit_strike'; // 灵力冲击
        break;
      case 'flame_burst':
        skillId = 'flame_burst'; // 烈焰爆发
        break;
      case 'meditation':
        skillId = 'meditation'; // 冥想术
        break;
      case 'iron_body':
        skillId = 'iron_body'; // 金刚不坏身
        break;
    }

    if (skillId != null && !learnedSkills.contains(skillId)) {
      learnedSkills.add(skillId);
    }
  }

  // 同步已学习的功法到技能列表（用于修复旧数据）
  void syncLearnedSkills() {
    for (final learnedTech in learnedTechniques) {
      _addSkillFromTechnique(learnedTech.techniqueId);
    }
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
  
  // 获取攻速加成
  double get attackSpeedMultiplier {
    double multiplier = 1.0;
    for (final learnedTech in learnedTechniques) {
      final effects = learnedTech.getCurrentEffects();
      multiplier *= effects['attack_speed_multiplier'] ?? 1.0;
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

  // 材料管理方法
  int getMaterialCount(String materialId) {
    return materials[materialId] ?? 0;
  }

  void addMaterial(String materialId, int count) {
    materials[materialId] = getMaterialCount(materialId) + count;
  }

  bool hasMaterials(Map<String, int> requiredMaterials) {
    for (final entry in requiredMaterials.entries) {
      if (getMaterialCount(entry.key) < entry.value) {
        return false;
      }
    }
    return true;
  }

  void consumeMaterials(Map<String, int> requiredMaterials) {
    for (final entry in requiredMaterials.entries) {
      materials[entry.key] = getMaterialCount(entry.key) - entry.value;
      if (materials[entry.key]! <= 0) {
        materials.remove(entry.key);
      }
    }
  }
}
