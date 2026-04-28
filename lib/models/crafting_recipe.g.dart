// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'crafting_recipe.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CraftingRecipe _$CraftingRecipeFromJson(Map<String, dynamic> json) =>
    CraftingRecipe(
      id: json['id'] as String,
      name: json['name'] as String,
      resultEquipmentId: json['resultEquipmentId'] as String,
      materials: Map<String, int>.from(json['materials'] as Map),
      spiritStoneCost: (json['spiritStoneCost'] as num).toInt(),
      successRate: (json['successRate'] as num).toDouble(),
      playerLevelRequired: (json['playerLevelRequired'] as num?)?.toInt() ?? 0,
      resultQuality:
          $enumDecodeNullable(
            _$EquipmentQualityEnumMap,
            json['resultQuality'],
          ) ??
          EquipmentQuality.common,
    );

Map<String, dynamic> _$CraftingRecipeToJson(CraftingRecipe instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'resultEquipmentId': instance.resultEquipmentId,
      'materials': instance.materials,
      'spiritStoneCost': instance.spiritStoneCost,
      'successRate': instance.successRate,
      'playerLevelRequired': instance.playerLevelRequired,
      'resultQuality': _$EquipmentQualityEnumMap[instance.resultQuality]!,
    };

const _$EquipmentQualityEnumMap = {
  EquipmentQuality.common: 'common',
  EquipmentQuality.uncommon: 'uncommon',
  EquipmentQuality.rare: 'rare',
  EquipmentQuality.epic: 'epic',
  EquipmentQuality.legendary: 'legendary',
};
