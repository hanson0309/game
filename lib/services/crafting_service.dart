import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/crafting_recipe.dart';
import '../models/player.dart';
import '../models/equipment_item.dart';

enum CraftingResultType {
  success,
  failure,
  critical, // Critical success
}

class CraftingResult {
  final CraftingResultType type;
  final EquipmentItem? equipment;
  final String message;
  final Map<String, int>? returnedMaterials; // Materials returned on failure

  CraftingResult({
    required this.type,
    this.equipment,
    required this.message,
    this.returnedMaterials,
  });
}

class CraftingService extends ChangeNotifier {
  final Random _random = Random();
  List<CraftingRecipe> _availableRecipes = [];

  List<CraftingRecipe> get availableRecipes => _availableRecipes;

  void initializeRecipes(int playerLevel) {
    _availableRecipes = CraftingRecipe.getRecipesByLevel(playerLevel);
    notifyListeners();
  }

  bool canCraft(CraftingRecipe recipe, Player player) {
    // Check level
    if (player.level < recipe.playerLevelRequired) {
      return false;
    }

    // Check spirit stones
    if (player.spiritStones < recipe.spiritStoneCost) {
      return false;
    }

    // Check materials
    return player.hasMaterials(recipe.materials);
  }

  Future<CraftingResult> craft(CraftingRecipe recipe, Player player) async {
    if (!canCraft(recipe, player)) {
      return CraftingResult(
        type: CraftingResultType.failure,
        message: 'Insufficient materials or spirit stones',
      );
    }

    // Determine success rate
    final roll = _random.nextDouble();
    final isCritical = roll < 0.05; // 5% critical
    final isSuccess = roll < recipe.successRate || isCritical;

    if (isSuccess) {
      // Success: consume all materials and spirit stones
      player.consumeMaterials(recipe.materials);
      player.spiritStones -= recipe.spiritStoneCost;

      // Create equipment
      var quality = recipe.resultQuality;
      if (isCritical && quality.index < EquipmentQuality.values.length - 1) {
        quality = EquipmentQuality.values[quality.index + 1];
      }

      final equipment = _createEquipment(recipe, quality);

      if (kDebugMode) {
        print('[CraftingService] Crafting successful: ${recipe.name}, quality: ${quality.name}');
      }

      return CraftingResult(
        type: isCritical ? CraftingResultType.critical : CraftingResultType.success,
        equipment: equipment,
        message: isCritical ? 'Critical success! Quality upgraded!' : 'Crafting successful!',
      );
    } else {
      // Failure: return 50% materials, consume 50% spirit stones
      final returnedMaterials = <String, int>{};
      for (final entry in recipe.materials.entries) {
        final returned = (entry.value * 0.5).ceil();
        if (returned > 0) {
          returnedMaterials[entry.key] = returned;
          player.addMaterial(entry.key, returned);
        }
      }

      player.consumeMaterials(recipe.materials);
      player.spiritStones -= (recipe.spiritStoneCost * 0.5).ceil();

      if (kDebugMode) {
        print('[CraftingService] Crafting failed: ${recipe.name}');
      }

      return CraftingResult(
        type: CraftingResultType.failure,
        message: 'Crafting failed...',
        returnedMaterials: returnedMaterials,
      );
    }
  }

  EquipmentItem _createEquipment(CraftingRecipe recipe, EquipmentQuality quality) {
    // Create equipment based on recipe
    final equipmentData = _getEquipmentData(recipe.resultEquipmentId);

    return EquipmentItem.fromShopData(
      recipe.name,
      equipmentData['description'] ?? '',
      recipe.resultEquipmentId.hashCode,
      equipmentData,
    );
  }

  Map<String, dynamic> _getEquipmentData(String equipmentId) {
    // Equipment attribute data
    final equipmentStats = {
      // Qi Refining stage
      'beast_hide_bracers': {'defense': 5, 'health': 20},
      'beast_bone_dagger': {'attack': 15},
      'spirit_stone_amulet': {'mana': 30},
      'beast_hide_light_armor': {'defense': 12, 'health': 40},
      'spirit_herb_belt': {'health': 50, 'mana': 20},

      // Foundation Establishment stage
      'beast_battle_armor': {'defense': 30, 'health': 100},
      'blood_refined_sword': {'attack': 45, 'health': 30},
      'magic_crystal_staff': {'attack': 40, 'mana': 80},
      'elemental_amulet': {'attack': 20, 'mana': 100},
      'pill_heart_mirror': {'defense': 25, 'health': 120, 'mana': 50},

      // Golden Core stage
      'beast_core_armor': {'defense': 60, 'health': 250},
      'demon_core_robe': {'defense': 50, 'mana': 300},
      'shadow_blade': {'attack': 100, 'mana': 100},
      'soul_halberd': {'attack': 90, 'health': 150},
      'technique_jade_pendant': {'attack': 50, 'defense': 50, 'mana': 200},
      'primordial_bracers': {'attack': 40, 'defense': 40, 'health': 200, 'mana': 150},
    };

    return equipmentStats[equipmentId] ?? {};
  }

  List<CraftingRecipe> getAvailableRecipes(Player player) {
    return _availableRecipes.where((recipe) {
      return player.level >= recipe.playerLevelRequired;
    }).toList();
  }

  List<CraftingRecipe> getCraftableRecipes(Player player) {
    return getAvailableRecipes(player).where((recipe) {
      return canCraft(recipe, player);
    }).toList();
  }
}
