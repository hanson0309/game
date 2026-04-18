// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'map_area.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MapArea _$MapAreaFromJson(Map<String, dynamic> json) => MapArea(
  id: json['id'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  width: (json['width'] as num).toDouble(),
  height: (json['height'] as num).toDouble(),
  minLevel: (json['minLevel'] as num).toInt(),
  maxLevel: (json['maxLevel'] as num).toInt(),
  enemyTypes: (json['enemyTypes'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
  spawnRates: (json['spawnRates'] as Map<String, dynamic>).map(
    (k, e) => MapEntry(k, (e as num).toDouble()),
  ),
  maxEnemies: (json['maxEnemies'] as num).toInt(),
  spawnInterval: (json['spawnInterval'] as num).toDouble(),
);

Map<String, dynamic> _$MapAreaToJson(MapArea instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'width': instance.width,
  'height': instance.height,
  'minLevel': instance.minLevel,
  'maxLevel': instance.maxLevel,
  'enemyTypes': instance.enemyTypes,
  'spawnRates': instance.spawnRates,
  'maxEnemies': instance.maxEnemies,
  'spawnInterval': instance.spawnInterval,
};
