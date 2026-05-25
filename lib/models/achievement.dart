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

  // Predefined achievement list
  static const List<Achievement> allAchievements = [
    // ========== Realm Breakthrough Achievements ==========
    Achievement(
      id: 'first_breakthrough',
      name: 'First Glimpse',
      description: 'Break through to Qi Refining Realm',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.common,
      targetValue: 1,
      rewards: {'spiritStones': 100, 'cultivationPoints': 50},
      iconPath: 'assets/images/achievements/first_breakthrough.png',
    ),
    Achievement(
      id: 'foundation_builder',
      name: 'Foundation Cultivator',
      description: 'Break through to Foundation Establishment Realm',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.common,
      targetValue: 2,
      rewards: {'spiritStones': 300, 'cultivationPoints': 100},
      iconPath: 'assets/images/achievements/foundation_builder.png',
    ),
    Achievement(
      id: 'golden_core',
      name: 'Golden Core Path',
      description: 'Form Golden Core and enter Golden Core Realm',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.rare,
      targetValue: 3,
      rewards: {'spiritStones': 1000, 'cultivationPoints': 300},
      iconPath: 'assets/images/achievements/golden_core.png',
    ),
    Achievement(
      id: 'nascent_soul',
      name: 'Nascent Soul Realm',
      description: 'Nascent Soul emerges, transcending mortality',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.epic,
      targetValue: 4,
      rewards: {'spiritStones': 3000, 'cultivationPoints': 800},
      iconPath: 'assets/images/achievements/nascent_soul.png',
    ),
    Achievement(
      id: 'spirit_transformation',
      name: 'Spirit Transformation',
      description: 'Break through to Spirit Transformation Realm',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.epic,
      targetValue: 5,
      rewards: {'spiritStones': 5000, 'cultivationPoints': 1500},
      iconPath: 'assets/images/achievements/spirit_transformation.png',
    ),
    Achievement(
      id: 'void_refinement',
      name: 'Void Refinement',
      description: 'Break through to Void Refinement Realm, transcending the mundane',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.legendary,
      targetValue: 6,
      rewards: {'spiritStones': 10000, 'cultivationPoints': 3000},
      iconPath: 'assets/images/achievements/void_refinement.png',
    ),
    Achievement(
      id: 'immortal_ascension',
      name: 'Immortal Ascension',
      description: 'Break through to Ascension Realm, becoming a true immortal',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.legendary,
      targetValue: 10,
      rewards: {'spiritStones': 50000, 'cultivationPoints': 10000},
      iconPath: 'assets/images/achievements/immortal_ascension.png',
    ),

    // ========== Layer Breakthrough Achievements ==========
    Achievement(
      id: 'layer_10',
      name: 'Ten Layers',
      description: 'Reach layer 10 in any realm',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.common,
      targetValue: 10,
      rewards: {'spiritStones': 500, 'cultivationPoints': 200},
      iconPath: 'assets/images/achievements/layer_10.png',
    ),
    Achievement(
      id: 'total_layers_50',
      name: 'Fifty Layers',
      description: 'Break through 50 layers in total',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.rare,
      targetValue: 50,
      rewards: {'spiritStones': 2000, 'cultivationPoints': 1000},
      iconPath: 'assets/images/achievements/total_layers_50.png',
    ),
    Achievement(
      id: 'total_layers_100',
      name: 'Hundred Layers',
      description: 'Break through 100 layers in total',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.epic,
      targetValue: 100,
      rewards: {'spiritStones': 5000, 'cultivationPoints': 3000},
      iconPath: 'assets/images/achievements/total_layers_100.png',
    ),

    // ========== Cultivation Count Achievements ==========
    Achievement(
      id: 'cultivate_100',
      name: 'Diligent Cultivator',
      description: 'Cultivate 100 times in total',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.common,
      targetValue: 100,
      rewards: {'spiritStones': 200, 'cultivationPoints': 100},
      iconPath: 'assets/images/achievements/cultivate_100.png',
    ),
    Achievement(
      id: 'cultivate_1000',
      name: 'Cultivation Expert',
      description: 'Cultivate 1000 times in total',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.rare,
      targetValue: 1000,
      rewards: {'spiritStones': 1000, 'cultivationPoints': 500},
      iconPath: 'assets/images/achievements/cultivate_1000.png',
    ),
    Achievement(
      id: 'cultivate_10000',
      name: 'Cultivation Master',
      description: 'Cultivate 10000 times in total',
      type: AchievementType.cultivation,
      rarity: AchievementRarity.epic,
      targetValue: 10000,
      rewards: {'spiritStones': 5000, 'cultivationPoints': 3000},
      iconPath: 'assets/images/achievements/cultivate_10000.png',
    ),

    // ========== Technique Achievements ==========
    Achievement(
      id: 'first_technique',
      name: 'Technique Initiate',
      description: 'Learn your first technique',
      type: AchievementType.technique,
      rarity: AchievementRarity.common,
      targetValue: 1,
      rewards: {'spiritStones': 200, 'cultivationPoints': 100},
      iconPath: 'assets/images/achievements/first_technique.png',
    ),
    Achievement(
      id: 'technique_collector',
      name: 'Technique Collector',
      description: 'Learn 3 different techniques',
      type: AchievementType.technique,
      rarity: AchievementRarity.rare,
      targetValue: 3,
      rewards: {'spiritStones': 1000, 'cultivationPoints': 500},
      iconPath: 'assets/images/achievements/technique_collector.png',
    ),
    Achievement(
      id: 'technique_master',
      name: 'Technique Master',
      description: 'Learn 5 different techniques',
      type: AchievementType.technique,
      rarity: AchievementRarity.epic,
      targetValue: 5,
      rewards: {'spiritStones': 3000, 'cultivationPoints': 1500},
      iconPath: 'assets/images/achievements/technique_master.png',
    ),

    // ========== Equipment Achievements ==========
    Achievement(
      id: 'first_equipment',
      name: 'First Equipment',
      description: 'Obtain your first equipment',
      type: AchievementType.equipment,
      rarity: AchievementRarity.common,
      targetValue: 1,
      rewards: {'spiritStones': 100},
      iconPath: 'assets/images/achievements/first_equipment.png',
    ),
    Achievement(
      id: 'equipment_collector',
      name: 'Equipment Collector',
      description: 'Own 10 pieces of equipment',
      type: AchievementType.equipment,
      rarity: AchievementRarity.rare,
      targetValue: 10,
      rewards: {'spiritStones': 500, 'cultivationPoints': 200},
      iconPath: 'assets/images/achievements/equipment_collector.png',
    ),
    Achievement(
      id: 'equipment_hoarder',
      name: 'Equipment Hoarder',
      description: 'Own 50 pieces of equipment',
      type: AchievementType.equipment,
      rarity: AchievementRarity.epic,
      targetValue: 50,
      rewards: {'spiritStones': 2000, 'cultivationPoints': 1000},
      iconPath: 'assets/images/achievements/equipment_hoarder.png',
    ),

    // ========== General Achievements ==========
    Achievement(
      id: 'spirit_stones_1000',
      name: 'Small Fortune',
      description: 'Accumulate 1000 spirit stones',
      type: AchievementType.general,
      rarity: AchievementRarity.common,
      targetValue: 1000,
      rewards: {'spiritStones': 200},
      iconPath: 'assets/images/achievements/spirit_stones_1000.png',
    ),
    Achievement(
      id: 'spirit_stones_10000',
      name: 'Spirit Stone Tycoon',
      description: 'Accumulate 10000 spirit stones',
      type: AchievementType.general,
      rarity: AchievementRarity.rare,
      targetValue: 10000,
      rewards: {'spiritStones': 1000},
      iconPath: 'assets/images/achievements/spirit_stones_10000.png',
    ),
    Achievement(
      id: 'spirit_stones_100000',
      name: 'Wealthy Magnate',
      description: 'Accumulate 100000 spirit stones',
      type: AchievementType.general,
      rarity: AchievementRarity.epic,
      targetValue: 100000,
      rewards: {'spiritStones': 5000},
      iconPath: 'assets/images/achievements/spirit_stones_100000.png',
    ),
    Achievement(
      id: 'shop_purchase_10',
      name: 'Shopping Novice',
      description: 'Purchase items from shops 10 times',
      type: AchievementType.general,
      rarity: AchievementRarity.common,
      targetValue: 10,
      rewards: {'spiritStones': 300, 'cultivationPoints': 100},
      iconPath: 'assets/images/achievements/shop_purchase_10.png',
    ),
    Achievement(
      id: 'shop_purchase_100',
      name: 'Shopping Expert',
      description: 'Purchase items from shops 100 times',
      type: AchievementType.general,
      rarity: AchievementRarity.rare,
      targetValue: 100,
      rewards: {'spiritStones': 1500, 'cultivationPoints': 500},
      iconPath: 'assets/images/achievements/shop_purchase_100.png',
    ),
    Achievement(
      id: 'item_user_50',
      name: 'Item User',
      description: 'Use items 50 times',
      type: AchievementType.general,
      rarity: AchievementRarity.common,
      targetValue: 50,
      rewards: {'spiritStones': 400, 'cultivationPoints': 200},
      iconPath: 'assets/images/achievements/item_user_50.png',
    ),
    Achievement(
      id: 'item_user_500',
      name: 'Item Master',
      description: 'Use items 500 times',
      type: AchievementType.general,
      rarity: AchievementRarity.rare,
      targetValue: 500,
      rewards: {'spiritStones': 2000, 'cultivationPoints': 1000},
      iconPath: 'assets/images/achievements/item_user_500.png',
    ),
  ];

  // Get achievement by ID
  static Achievement? getAchievementById(String id) {
    try {
      return allAchievements.firstWhere((achievement) => achievement.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get achievements by type
  static List<Achievement> getAchievementsByType(AchievementType type) {
    return allAchievements.where((achievement) => achievement.type == type).toList();
  }

  // Get achievements by rarity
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

  // Get achievement info
  Achievement? get achievement => Achievement.getAchievementById(achievementId);

  // Update progress
  bool updateProgress(int value) {
    if (isCompleted) return false;

    currentProgress = value;
    final achievement = this.achievement;
    if (achievement != null && currentProgress >= achievement.targetValue) {
      isCompleted = true;
      completedAt = DateTime.now();
      return true; // Return true if achievement just completed
    }
    return false;
  }

  // Add progress
  bool addProgress(int value) {
    return updateProgress(currentProgress + value);
  }

  // Get progress percentage
  double get progressPercentage {
    final achievement = this.achievement;
    if (achievement == null) return 0.0;
    return (currentProgress / achievement.targetValue).clamp(0.0, 1.0);
  }

  // Claim reward
  bool claimReward() {
    if (!isCompleted || isRewardClaimed) return false;
    isRewardClaimed = true;
    return true;
  }
}
