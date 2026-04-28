import 'package:json_annotation/json_annotation.dart';
import '../models/equipment_item.dart';

part 'crafting_recipe.g.dart';

@JsonSerializable()
class CraftingRecipe {
  final String id;
  final String name;
  final String resultEquipmentId;
  final Map<String, int> materials; // 材料ID -> 数量
  final int spiritStoneCost;
  final double successRate; // 0.0-1.0
  final int playerLevelRequired;
  final EquipmentQuality resultQuality;

  const CraftingRecipe({
    required this.id,
    required this.name,
    required this.resultEquipmentId,
    required this.materials,
    required this.spiritStoneCost,
    required this.successRate,
    this.playerLevelRequired = 0,
    this.resultQuality = EquipmentQuality.common,
  });

  factory CraftingRecipe.fromJson(Map<String, dynamic> json) => _$CraftingRecipeFromJson(json);
  Map<String, dynamic> toJson() => _$CraftingRecipeToJson(this);

  // 所有配方
  static const List<CraftingRecipe> allRecipes = [
    // 练气期装备
    CraftingRecipe(
      id: 'beast_hide_bracers',
      name: '兽皮护腕',
      resultEquipmentId: 'beast_hide_bracers',
      materials: {'beast_hide': 3},
      spiritStoneCost: 50,
      successRate: 1.0,
      playerLevelRequired: 0,
      resultQuality: EquipmentQuality.common,
    ),
    CraftingRecipe(
      id: 'beast_bone_dagger',
      name: '兽骨短刀',
      resultEquipmentId: 'beast_bone_dagger',
      materials: {'beast_bone': 2, 'beast_fang': 1},
      spiritStoneCost: 80,
      successRate: 1.0,
      playerLevelRequired: 0,
      resultQuality: EquipmentQuality.uncommon,
    ),
    CraftingRecipe(
      id: 'spirit_stone_amulet',
      name: '灵石护符',
      resultEquipmentId: 'spirit_stone_amulet',
      materials: {'spirit_stone_fragment': 5},
      spiritStoneCost: 60,
      successRate: 1.0,
      playerLevelRequired: 0,
      resultQuality: EquipmentQuality.common,
    ),
    CraftingRecipe(
      id: 'beast_hide_light_armor',
      name: '兽皮轻甲',
      resultEquipmentId: 'beast_hide_light_armor',
      materials: {'beast_hide': 5, 'beast_bone': 2},
      spiritStoneCost: 120,
      successRate: 1.0,
      playerLevelRequired: 1,
      resultQuality: EquipmentQuality.uncommon,
    ),
    CraftingRecipe(
      id: 'spirit_herb_belt',
      name: '灵草腰带',
      resultEquipmentId: 'spirit_herb_belt',
      materials: {'spirit_herbs': 3, 'beast_hide': 2},
      spiritStoneCost: 100,
      successRate: 1.0,
      playerLevelRequired: 1,
      resultQuality: EquipmentQuality.uncommon,
    ),

    // 筑基期装备
    CraftingRecipe(
      id: 'beast_battle_armor',
      name: '妖兽战甲',
      resultEquipmentId: 'beast_battle_armor',
      materials: {'beast_blood': 3, 'beast_hide': 10},
      spiritStoneCost: 300,
      successRate: 0.95,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.rare,
    ),
    CraftingRecipe(
      id: 'blood_refined_sword',
      name: '血炼长剑',
      resultEquipmentId: 'blood_refined_sword',
      materials: {'beast_blood': 2, 'beast_fang': 5, 'beast_bone': 5},
      spiritStoneCost: 350,
      successRate: 0.95,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.rare,
    ),
    CraftingRecipe(
      id: 'magic_crystal_staff',
      name: '魔晶法杖',
      resultEquipmentId: 'magic_crystal_staff',
      materials: {'magic_crystal': 2, 'spirit_stone_fragment': 10},
      spiritStoneCost: 400,
      successRate: 0.90,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.rare,
    ),
    CraftingRecipe(
      id: 'elemental_amulet',
      name: '元素护符',
      resultEquipmentId: 'elemental_amulet',
      materials: {'elemental_essence': 2, 'spirit_stone_fragment': 8},
      spiritStoneCost: 320,
      successRate: 0.95,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.rare,
    ),
    CraftingRecipe(
      id: 'pill_heart_mirror',
      name: '丹药护心镜',
      resultEquipmentId: 'pill_heart_mirror',
      materials: {'pill_fragment': 3, 'spirit_herbs': 8},
      spiritStoneCost: 380,
      successRate: 0.90,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.epic,
    ),

    // 金丹期装备
    CraftingRecipe(
      id: 'beast_core_armor',
      name: '妖丹战铠',
      resultEquipmentId: 'beast_core_armor',
      materials: {'beast_core': 2, 'beast_blood': 5},
      spiritStoneCost: 800,
      successRate: 0.85,
      playerLevelRequired: 3,
      resultQuality: EquipmentQuality.epic,
    ),
    CraftingRecipe(
      id: 'demon_core_robe',
      name: '魔核法袍',
      resultEquipmentId: 'demon_core_robe',
      materials: {'demon_core': 2, 'magic_crystal': 5},
      spiritStoneCost: 900,
      successRate: 0.80,
      playerLevelRequired: 3,
      resultQuality: EquipmentQuality.epic,
    ),
    CraftingRecipe(
      id: 'shadow_blade',
      name: '暗影之刃',
      resultEquipmentId: 'shadow_blade',
      materials: {'shadow_essence': 1, 'demon_core': 3, 'beast_core': 2},
      spiritStoneCost: 1200,
      successRate: 0.75,
      playerLevelRequired: 3,
      resultQuality: EquipmentQuality.legendary,
    ),
    CraftingRecipe(
      id: 'soul_halberd',
      name: '灵魂战戟',
      resultEquipmentId: 'soul_halberd',
      materials: {'soul_crystal': 1, 'elemental_essence': 5},
      spiritStoneCost: 1000,
      successRate: 0.80,
      playerLevelRequired: 3,
      resultQuality: EquipmentQuality.legendary,
    ),
    CraftingRecipe(
      id: 'technique_jade_pendant',
      name: '功法玉佩',
      resultEquipmentId: 'technique_jade_pendant',
      materials: {'technique_fragment': 2, 'soul_crystal': 1},
      spiritStoneCost: 1500,
      successRate: 0.70,
      playerLevelRequired: 4,
      resultQuality: EquipmentQuality.legendary,
    ),
    CraftingRecipe(
      id: 'primordial_bracers',
      name: '混元护腕',
      resultEquipmentId: 'primordial_bracers',
      materials: {'beast_core': 1, 'demon_core': 1, 'technique_fragment': 1},
      spiritStoneCost: 1800,
      successRate: 0.65,
      playerLevelRequired: 4,
      resultQuality: EquipmentQuality.legendary,
    ),
  ];

  static CraftingRecipe? getRecipeById(String id) {
    try {
      return allRecipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<CraftingRecipe> getRecipesByLevel(int playerLevel) {
    return allRecipes.where((recipe) => recipe.playerLevelRequired <= playerLevel).toList();
  }
}
