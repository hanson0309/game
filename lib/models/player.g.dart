// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'player.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Player _$PlayerFromJson(Map<String, dynamic> json) => Player(
  name: json['name'] as String,
  level: (json['level'] as num?)?.toInt() ?? 0,
  currentLayer: (json['currentLayer'] as num?)?.toInt() ?? 1,
  currentExp: (json['currentExp'] as num?)?.toInt() ?? 0,
  totalExp: (json['totalExp'] as num?)?.toInt() ?? 0,
  baseAttack: (json['baseAttack'] as num?)?.toDouble() ?? 10.0,
  baseDefense: (json['baseDefense'] as num?)?.toDouble() ?? 8.0,
  baseAttackSpeed: (json['baseAttackSpeed'] as num?)?.toDouble() ?? 1.0,
  baseHealth: (json['baseHealth'] as num?)?.toDouble() ?? 100.0,
  baseMana: (json['baseMana'] as num?)?.toDouble() ?? 50.0,
  currentHealth: (json['currentHealth'] as num?)?.toDouble(),
  currentMana: (json['currentMana'] as num?)?.toDouble(),
  isAutoTraining: json['isAutoTraining'] as bool? ?? false,
  lastTrainingTime: json['lastTrainingTime'] == null
      ? null
      : DateTime.parse(json['lastTrainingTime'] as String),
  spiritStones: (json['spiritStones'] as num?)?.toInt() ?? 1000,
  cultivationPoints: (json['cultivationPoints'] as num?)?.toInt() ?? 0,
  materials: (json['materials'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toInt()),
  ),
  learnedTechniques: (json['learnedTechniques'] as List<dynamic>?)
      ?.map((e) => LearnedTechnique.fromJson(e as Map<String, dynamic>))
      .toList(),
  learnedSkills: (json['learnedSkills'] as List<dynamic>?)
      ?.map((e) => e as String)
      .toList(),
  totalLayersBroken: (json['totalLayersBroken'] as num?)?.toInt() ?? 0,
  shopPurchaseCount: (json['shopPurchaseCount'] as num?)?.toInt() ?? 0,
  itemUseCount: (json['itemUseCount'] as num?)?.toInt() ?? 0,
  maxSpiritStones: (json['maxSpiritStones'] as num?)?.toInt() ?? 0,
  cultivationCount: (json['cultivationCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PlayerToJson(Player instance) => <String, dynamic>{
  'name': instance.name,
  'level': instance.level,
  'currentLayer': instance.currentLayer,
  'currentExp': instance.currentExp,
  'totalExp': instance.totalExp,
  'baseAttack': instance.baseAttack,
  'baseDefense': instance.baseDefense,
  'baseAttackSpeed': instance.baseAttackSpeed,
  'baseHealth': instance.baseHealth,
  'baseMana': instance.baseMana,
  'currentHealth': instance.currentHealth,
  'currentMana': instance.currentMana,
  'isAutoTraining': instance.isAutoTraining,
  'lastTrainingTime': instance.lastTrainingTime?.toIso8601String(),
  'spiritStones': instance.spiritStones,
  'cultivationPoints': instance.cultivationPoints,
  'materials': instance.materials,
  'learnedTechniques': instance.learnedTechniques,
  'learnedSkills': instance.learnedSkills,
  'totalLayersBroken': instance.totalLayersBroken,
  'shopPurchaseCount': instance.shopPurchaseCount,
  'itemUseCount': instance.itemUseCount,
  'maxSpiritStones': instance.maxSpiritStones,
  'cultivationCount': instance.cultivationCount,
};
