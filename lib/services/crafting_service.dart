import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/crafting_recipe.dart';
import '../models/player.dart';
import '../models/equipment_item.dart';

enum CraftingResultType {
  success,
  failure,
  critical, // 暴击成功
}

class CraftingResult {
  final CraftingResultType type;
  final EquipmentItem? equipment;
  final String message;
  final Map<String, int>? returnedMaterials; // 失败时返还的材料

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
    // 检查等级
    if (player.level < recipe.playerLevelRequired) {
      return false;
    }

    // 检查灵石
    if (player.spiritStones < recipe.spiritStoneCost) {
      return false;
    }

    // 检查材料
    return player.hasMaterials(recipe.materials);
  }

  Future<CraftingResult> craft(CraftingRecipe recipe, Player player) async {
    if (!canCraft(recipe, player)) {
      return CraftingResult(
        type: CraftingResultType.failure,
        message: '材料或灵石不足',
      );
    }

    // 判定成功率
    final roll = _random.nextDouble();
    final isCritical = roll < 0.05; // 5%暴击
    final isSuccess = roll < recipe.successRate || isCritical;

    if (isSuccess) {
      // 成功：消耗全部材料和灵石
      player.consumeMaterials(recipe.materials);
      player.spiritStones -= recipe.spiritStoneCost;

      // 创建装备
      var quality = recipe.resultQuality;
      if (isCritical && quality.index < EquipmentQuality.values.length - 1) {
        quality = EquipmentQuality.values[quality.index + 1];
      }

      final equipment = _createEquipment(recipe, quality);

      if (kDebugMode) {
        print('[CraftingService] 锻造成功: ${recipe.name}, 品质: ${quality.name}');
      }

      return CraftingResult(
        type: isCritical ? CraftingResultType.critical : CraftingResultType.success,
        equipment: equipment,
        message: isCritical ? '暴击成功！品质提升！' : '锻造成功！',
      );
    } else {
      // 失败：返还50%材料，消耗50%灵石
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
        print('[CraftingService] 锻造失败: ${recipe.name}');
      }

      return CraftingResult(
        type: CraftingResultType.failure,
        message: '锻造失败...',
        returnedMaterials: returnedMaterials,
      );
    }
  }

  EquipmentItem _createEquipment(CraftingRecipe recipe, EquipmentQuality quality) {
    // 根据配方创建装备
    final equipmentData = _getEquipmentData(recipe.resultEquipmentId);

    return EquipmentItem.fromShopData(
      recipe.name,
      equipmentData['description'] ?? '',
      recipe.resultEquipmentId.hashCode,
      equipmentData,
    );
  }

  Map<String, dynamic> _getEquipmentData(String equipmentId) {
    // 装备属性数据
    final equipmentStats = {
      // 练气期
      'beast_hide_bracers': {'defense': 5, 'health': 20},
      'beast_bone_dagger': {'attack': 15},
      'spirit_stone_amulet': {'mana': 30},
      'beast_hide_light_armor': {'defense': 12, 'health': 40},
      'spirit_herb_belt': {'health': 50, 'mana': 20},

      // 筑基期
      'beast_battle_armor': {'defense': 30, 'health': 100},
      'blood_refined_sword': {'attack': 45, 'health': 30},
      'magic_crystal_staff': {'attack': 40, 'mana': 80},
      'elemental_amulet': {'attack': 20, 'mana': 100},
      'pill_heart_mirror': {'defense': 25, 'health': 120, 'mana': 50},

      // 金丹期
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
