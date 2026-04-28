// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'material_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MaterialItem _$MaterialItemFromJson(Map<String, dynamic> json) => MaterialItem(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  rarity: $enumDecode(
    _$ItemRarityEnumMap,
    json['rarity'],
    unknownValue: ItemRarity.common,
  ),
  sellPrice: (json['sellPrice'] as num).toInt(),
  iconPath: json['iconPath'] as String?,
);

Map<String, dynamic> _$MaterialItemToJson(MaterialItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'rarity': _$ItemRarityEnumMap[instance.rarity]!,
      'sellPrice': instance.sellPrice,
      'iconPath': instance.iconPath,
    };

const _$ItemRarityEnumMap = {
  ItemRarity.common: 'common',
  ItemRarity.uncommon: 'uncommon',
  ItemRarity.rare: 'rare',
  ItemRarity.epic: 'epic',
  ItemRarity.legendary: 'legendary',
  ItemRarity.mythic: 'mythic',
};
