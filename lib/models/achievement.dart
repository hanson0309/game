import 'package:json_annotation/json_annotation.dart';

part 'achievement.g.dart';

enum AchievementType {
  cultivation,  // 修炼相关
  combat,      // 战斗相关
  equipment,   // 装备相关
  technique,   // 功法相关
  general,     // 通用成就
}

enum AchievementRarity {
  common,      // 普通
  rare,        // 稀有
  epic,        // 史诗
  legendary,   // 传说
}

@JsonSerializable()
class Achievement {
  final String id;
  final String name;
  final String description;
  final AchievementType type;
  final AchievementRarity rarity;
  final int targetValue;
  final Map<String, dynamic> rewards;
  final String iconPath;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.rarity,
    required this.targetValue,
    required this.rewards,
    required this.iconPath,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) => _$AchievementFromJson(json);
  Map<String, dynamic> toJson() => _$AchievementToJson(this);

  // 预定义的成就列表
  static const List<Achievement> allAchievements = [
    // ========== 境界突破成就 ==========
    Achievement(
      id: 'first_breakthrough',
      name: '初窥门径',
      description: '突破到练气期',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.common,
      targetValue: 1,
      rewards: {'spiritStones': 100, 'cultivationPoints': 50},
      iconPath: 'assets/images/achievements/first_breakthrough.png',
    ),
    Achievement(
      id: 'foundation_builder',
      name: '筑基修士',
      description: '突破到筑基期',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.common,
      targetValue: 2,
      rewards: {'spiritStones': 300, 'cultivationPoints': 100},
      iconPath: 'assets/images/achievements/foundation_builder.png',
    ),
    Achievement(
      id: 'golden_core',
      name: '金丹大道',
      description: '凝结金丹，踏入金丹期',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.rare,
      targetValue: 3,
      rewards: {'spiritStones': 1000, 'cultivationPoints': 300},
      iconPath: 'assets/images/achievements/golden_core.png',
    ),
    Achievement(
      id: 'nascent_soul',
      name: '元婴之境',
      description: '元婴出窍，超凡脱俗',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.epic,
      targetValue: 4,
      rewards: {'spiritStones': 3000, 'cultivationPoints': 800},
      iconPath: 'assets/images/achievements/nascent_soul.png',
    ),
    Achievement(
      id: 'spirit_transformation',
      name: '化神通玄',
      description: '突破到化神期',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.epic,
      targetValue: 5,
      rewards: {'spiritStones': 5000, 'cultivationPoints': 1500},
      iconPath: 'assets/images/achievements/spirit_transformation.png',
    ),
    Achievement(
      id: 'void_refinement',
      name: '炼虚合道',
      description: '突破到炼虚期，超脱凡俗',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.legendary,
      targetValue: 6,
      rewards: {'spiritStones': 10000, 'cultivationPoints': 3000},
      iconPath: 'assets/images/achievements/void_refinement.png',
    ),
    Achievement(
      id: 'immortal_ascension',
      name: '飞升仙界',
      description: '突破到飞升期，成为真正的仙人',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.legendary,
      targetValue: 10,
      rewards: {'spiritStones': 50000, 'cultivationPoints': 10000},
      iconPath: 'assets/images/achievements/immortal_ascension.png',
    ),

    // ========== 小境界突破成就 ==========
    Achievement(
      id: 'layer_10',
      name: '十层之境',
      description: '在任意境界达到第10层',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.common,
      targetValue: 10,
      rewards: {'spiritStones': 500, 'cultivationPoints': 200},
      iconPath: 'assets/images/achievements/layer_10.png',
    ),
    Achievement(
      id: 'total_layers_50',
      name: '五十层修为',
      description: '累计突破50个小境界',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.rare,
      targetValue: 50,
      rewards: {'spiritStones': 2000, 'cultivationPoints': 1000},
      iconPath: 'assets/images/achievements/total_layers_50.png',
    ),
    Achievement(
      id: 'total_layers_100',
      name: '百层修为',
      description: '累计突破100个小境界',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.epic,
      targetValue: 100,
      rewards: {'spiritStones': 5000, 'cultivationPoints': 3000},
      iconPath: 'assets/images/achievements/total_layers_100.png',
    ),

    // ========== 修炼次数成就 ==========
    Achievement(
      id: 'cultivate_100',
      name: '勤修苦练',
      description: '累计修炼100次',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.common,
      targetValue: 100,
      rewards: {'spiritStones': 200, 'cultivationPoints': 100},
      iconPath: 'assets/images/achievements/cultivate_100.png',
    ),
    Achievement(
      id: 'cultivate_1000',
      name: '修炼达人',
      description: '累计修炼1000次',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.rare,
      targetValue: 1000,
      rewards: {'spiritStones': 1000, 'cultivationPoints': 500},
      iconPath: 'assets/images/achievements/cultivate_1000.png',
    ),
    Achievement(
      id: 'cultivate_10000',
      name: '修炼大师',
      description: '累计修炼10000次',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.epic,
      targetValue: 10000,
      rewards: {'spiritStones': 5000, 'cultivationPoints': 3000},
      iconPath: 'assets/images/achievements/cultivate_10000.png',
    ),

    // ========== 功法成就 ==========
    Achievement(
      id: 'first_technique',
      name: '功法入门',
      description: '学会第一个功法',
      type: AchievementType.technique,
      rarity: AchievementRarity.common,
      targetValue: 1,
      rewards: {'spiritStones': 200, 'cultivationPoints': 100},
      iconPath: 'assets/images/achievements/first_technique.png',
    ),
    Achievement(
      id: 'technique_collector',
      name: '功法收集者',
      description: '学会3个不同的功法',
      type: AchievementType.technique,
      rarity: AchievementRarity.rare,
      targetValue: 3,
      rewards: {'spiritStones': 1000, 'cultivationPoints': 500},
      iconPath: 'assets/images/achievements/technique_collector.png',
    ),
    Achievement(
      id: 'technique_master',
      name: '功法大师',
      description: '学会5个不同的功法',
      type: AchievementType.technique,
      rarity: AchievementRarity.epic,
      targetValue: 5,
      rewards: {'spiritStones': 3000, 'cultivationPoints': 1500},
      iconPath: 'assets/images/achievements/technique_master.png',
    ),

    // ========== 装备成就 ==========
    Achievement(
      id: 'first_equipment',
      name: '初次装备',
      description: '获得第一件装备',
      type: AchievementType.equipment,
      rarity: AchievementRarity.common,
      targetValue: 1,
      rewards: {'spiritStones': 100},
      iconPath: 'assets/images/achievements/first_equipment.png',
    ),
    Achievement(
      id: 'equipment_collector',
      name: '装备收集者',
      description: '拥有10件装备',
      type: AchievementType.equipment,
      rarity: AchievementRarity.rare,
      targetValue: 10,
      rewards: {'spiritStones': 500, 'cultivationPoints': 200},
      iconPath: 'assets/images/achievements/equipment_collector.png',
    ),
    Achievement(
      id: 'equipment_hoarder',
      name: '装备囤积者',
      description: '拥有50件装备',
      type: AchievementType.equipment,
      rarity: AchievementRarity.epic,
      targetValue: 50,
      rewards: {'spiritStones': 2000, 'cultivationPoints': 1000},
      iconPath: 'assets/images/achievements/equipment_hoarder.png',
    ),

    // ========== 通用成就 ==========
    Achievement(
      id: 'spirit_stones_1000',
      name: '小有积蓄',
      description: '累计拥有1000灵石',
      type: AchievementType.general,
      rarity: AchievementRarity.common,
      targetValue: 1000,
      rewards: {'spiritStones': 200},
      iconPath: 'assets/images/achievements/spirit_stones_1000.png',
    ),
    Achievement(
      id: 'spirit_stones_10000',
      name: '灵石大户',
      description: '累计拥有10000灵石',
      type: AchievementType.general,
      rarity: AchievementRarity.rare,
      targetValue: 10000,
      rewards: {'spiritStones': 1000},
      iconPath: 'assets/images/achievements/spirit_stones_10000.png',
    ),
    Achievement(
      id: 'spirit_stones_100000',
      name: '富甲一方',
      description: '累计拥有100000灵石',
      type: AchievementType.general,
      rarity: AchievementRarity.epic,
      targetValue: 100000,
      rewards: {'spiritStones': 5000},
      iconPath: 'assets/images/achievements/spirit_stones_100000.png',
    ),
    Achievement(
      id: 'shop_purchase_10',
      name: '购物新手',
      description: '在商店购买10次物品',
      type: AchievementType.general,
      rarity: AchievementRarity.common,
      targetValue: 10,
      rewards: {'spiritStones': 300, 'cultivationPoints': 100},
      iconPath: 'assets/images/achievements/shop_purchase_10.png',
    ),
    Achievement(
      id: 'shop_purchase_100',
      name: '购物达人',
      description: '在商店购买100次物品',
      type: AchievementType.general,
      rarity: AchievementRarity.rare,
      targetValue: 100,
      rewards: {'spiritStones': 1500, 'cultivationPoints': 500},
      iconPath: 'assets/images/achievements/shop_purchase_100.png',
    ),
    Achievement(
      id: 'item_user_50',
      name: '道具使用者',
      description: '使用道具50次',
      type: AchievementType.general,
      rarity: AchievementRarity.common,
      targetValue: 50,
      rewards: {'spiritStones': 400, 'cultivationPoints': 200},
      iconPath: 'assets/images/achievements/item_user_50.png',
    ),
    Achievement(
      id: 'item_user_500',
      name: '道具大师',
      description: '使用道具500次',
      type: AchievementType.general,
      rarity: AchievementRarity.rare,
      targetValue: 500,
      rewards: {'spiritStones': 2000, 'cultivationPoints': 1000},
      iconPath: 'assets/images/achievements/item_user_500.png',
    ),
  ];

  // 根据ID获取成就
  static Achievement? getAchievementById(String id) {
    try {
      return allAchievements.firstWhere((achievement) => achievement.id == id);
    } catch (e) {
      return null;
    }
  }

  // 根据类型获取成就
  static List<Achievement> getAchievementsByType(AchievementType type) {
    return allAchievements.where((achievement) => achievement.type == type).toList();
  }

  // 根据稀有度获取成就
  static List<Achievement> getAchievementsByRarity(AchievementRarity rarity) {
    return allAchievements.where((achievement) => achievement.rarity == rarity).toList();
  }
}

@JsonSerializable()
class PlayerAchievement {
  final String achievementId;
  int currentProgress;
  bool isCompleted;
  DateTime? completedAt;
  bool isRewardClaimed;

  PlayerAchievement({
    required this.achievementId,
    this.currentProgress = 0,
    this.isCompleted = false,
    this.completedAt,
    this.isRewardClaimed = false,
  });

  factory PlayerAchievement.fromJson(Map<String, dynamic> json) => _$PlayerAchievementFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerAchievementToJson(this);

  // 获取成就信息
  Achievement? get achievement => Achievement.getAchievementById(achievementId);

  // 更新进度
  bool updateProgress(int value) {
    if (isCompleted) return false;
    
    currentProgress = value;
    final achievement = this.achievement;
    if (achievement != null && currentProgress >= achievement.targetValue) {
      isCompleted = true;
      completedAt = DateTime.now();
      return true; // 返回true表示成就刚完成
    }
    return false;
  }

  // 增加进度
  bool addProgress(int value) {
    return updateProgress(currentProgress + value);
  }

  // 获取进度百分比
  double get progressPercentage {
    final achievement = this.achievement;
    if (achievement == null) return 0.0;
    return (currentProgress / achievement.targetValue).clamp(0.0, 1.0);
  }

  // 领取奖励
  bool claimReward() {
    if (!isCompleted || isRewardClaimed) return false;
    isRewardClaimed = true;
    return true;
  }
}
