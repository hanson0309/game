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

  // All recipes
  static const List<CraftingRecipe> allRecipes = [
    // Qi Refining Realm equipment
    CraftingRecipe(
      id: 'beast_hide_bracers',
      name: 'Beast Hide Bracers',
      resultEquipmentId: 'beast_hide_bracers',
      materials: {'beast_hide': 3},
      spiritStoneCost: 50,
      successRate: 1.0,
      playerLevelRequired: 0,
      resultQuality: EquipmentQuality.common,
    ),
    CraftingRecipe(
      id: 'beast_bone_dagger',
      name: 'Beast Bone Dagger',
      resultEquipmentId: 'beast_bone_dagger',
      materials: {'beast_bone': 2, 'beast_fang': 1},
      spiritStoneCost: 80,
      successRate: 1.0,
      playerLevelRequired: 0,
      resultQuality: EquipmentQuality.uncommon,
    ),
    CraftingRecipe(
      id: 'spirit_stone_amulet',
      name: 'Spirit Stone Amulet',
      resultEquipmentId: 'spirit_stone_amulet',
      materials: {'spirit_stone_fragment': 5},
      spiritStoneCost: 60,
      successRate: 1.0,
      playerLevelRequired: 0,
      resultQuality: EquipmentQuality.common,
    ),
    CraftingRecipe(
      id: 'beast_hide_light_armor',
      name: 'Beast Hide Light Armor',
      resultEquipmentId: 'beast_hide_light_armor',
      materials: {'beast_hide': 5, 'beast_bone': 2},
      spiritStoneCost: 120,
      successRate: 1.0,
      playerLevelRequired: 1,
      resultQuality: EquipmentQuality.uncommon,
    ),
    CraftingRecipe(
      id: 'spirit_herb_belt',
      name: 'Spirit Herb Belt',
      resultEquipmentId: 'spirit_herb_belt',
      materials: {'spirit_herbs': 3, 'beast_hide': 2},
      spiritStoneCost: 100,
      successRate: 1.0,
      playerLevelRequired: 1,
      resultQuality: EquipmentQuality.uncommon,
    ),

    // Foundation Establishment Realm equipment
    CraftingRecipe(
      id: 'beast_battle_armor',
      name: 'Beast Battle Armor',
      resultEquipmentId: 'beast_battle_armor',
      materials: {'beast_blood': 3, 'beast_hide': 10},
      spiritStoneCost: 300,
      successRate: 0.95,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.rare,
    ),
    CraftingRecipe(
      id: 'blood_refined_sword',
      name: 'Blood Refined Sword',
      resultEquipmentId: 'blood_refined_sword',
      materials: {'beast_blood': 2, 'beast_fang': 5, 'beast_bone': 5},
      spiritStoneCost: 350,
      successRate: 0.95,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.rare,
    ),
    CraftingRecipe(
      id: 'magic_crystal_staff',
      name: 'Magic Crystal Staff',
      resultEquipmentId: 'magic_crystal_staff',
      materials: {'magic_crystal': 2, 'spirit_stone_fragment': 10},
      spiritStoneCost: 400,
      successRate: 0.90,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.rare,
    ),
    CraftingRecipe(
      id: 'elemental_amulet',
      name: 'Elemental Amulet',
      resultEquipmentId: 'elemental_amulet',
      materials: {'elemental_essence': 2, 'spirit_stone_fragment': 8},
      spiritStoneCost: 320,
      successRate: 0.95,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.rare,
    ),
    CraftingRecipe(
      id: 'pill_heart_mirror',
      name: 'Pill Heart Mirror',
      resultEquipmentId: 'pill_heart_mirror',
      materials: {'pill_fragment': 3, 'spirit_herbs': 8},
      spiritStoneCost: 380,
      successRate: 0.90,
      playerLevelRequired: 2,
      resultQuality: EquipmentQuality.epic,
    ),

    // Golden Core Realm equipment
    CraftingRecipe(
      id: 'beast_core_armor',
      name: 'Beast Core Armor',
      resultEquipmentId: 'beast_core_armor',
      materials: {'beast_core': 2, 'beast_blood': 5},
      spiritStoneCost: 800,
      successRate: 0.85,
      playerLevelRequired: 3,
      resultQuality: EquipmentQuality.epic,
    ),
    CraftingRecipe(
      id: 'demon_core_robe',
      name: 'Demon Core Robe',
      resultEquipmentId: 'demon_core_robe',
      materials: {'demon_core': 2, 'magic_crystal': 5},
      spiritStoneCost: 900,
      successRate: 0.80,
      playerLevelRequired: 3,
      resultQuality: EquipmentQuality.epic,
    ),
    CraftingRecipe(
      id: 'shadow_blade',
      name: 'Shadow Blade',
      resultEquipmentId: 'shadow_blade',
      materials: {'shadow_essence': 1, 'demon_core': 3, 'beast_core': 2},
      spiritStoneCost: 1200,
      successRate: 0.75,
      playerLevelRequired: 3,
      resultQuality: EquipmentQuality.legendary,
    ),
    CraftingRecipe(
      id: 'soul_halberd',
      name: 'Soul Halberd',
      resultEquipmentId: 'soul_halberd',
      materials: {'soul_crystal': 1, 'elemental_essence': 5},
      spiritStoneCost: 1000,
      successRate: 0.80,
      playerLevelRequired: 3,
      resultQuality: EquipmentQuality.legendary,
    ),
    CraftingRecipe(
      id: 'technique_jade_pendant',
      name: 'Technique Jade Pendant',
      resultEquipmentId: 'technique_jade_pendant',
      materials: {'technique_fragment': 2, 'soul_crystal': 1},
      spiritStoneCost: 1500,
      successRate: 0.70,
      playerLevelRequired: 4,
      resultQuality: EquipmentQuality.legendary,
    ),
    CraftingRecipe(
      id: 'primordial_bracers',
      name: 'Primordial Bracers',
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
