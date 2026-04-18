// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'skill.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Skill _$SkillFromJson(Map<String, dynamic> json) => Skill(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  type: json['type'] as String,
  cooldown: (json['cooldown'] as num).toInt(),
  cost: (json['cost'] as num).toInt(),
  damageMultiplier: (json['damageMultiplier'] as num?)?.toDouble() ?? 1.0,
  healAmount: (json['healAmount'] as num?)?.toDouble(),
  buffEffects: (json['buffEffects'] as Map<String, dynamic>?)?.map(
    (k, e) => MapEntry(k, (e as num).toDouble()),
  ),
  duration: (json['duration'] as num?)?.toInt() ?? 0,
  element: json['element'] as String,
);

Map<String, dynamic> _$SkillToJson(Skill instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'type': instance.type,
  'cooldown': instance.cooldown,
  'cost': instance.cost,
  'damageMultiplier': instance.damageMultiplier,
  'healAmount': instance.healAmount,
  'buffEffects': instance.buffEffects,
  'duration': instance.duration,
  'element': instance.element,
};
