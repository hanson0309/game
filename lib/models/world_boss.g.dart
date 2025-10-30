// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'world_boss.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WorldBoss _$WorldBossFromJson(Map<String, dynamic> json) => WorldBoss(
  bossId: json['bossId'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  level: (json['level'] as num).toInt(),
  maxHealth: (json['maxHealth'] as num).toInt(),
  currentHealth: (json['currentHealth'] as num).toInt(),
  attack: (json['attack'] as num).toInt(),
  defense: (json['defense'] as num).toInt(),
  imagePath: json['imagePath'] as String,
  spawnTime: DateTime.parse(json['spawnTime'] as String),
  defeatTime: json['defeatTime'] == null
      ? null
      : DateTime.parse(json['defeatTime'] as String),
  skills:
      (json['skills'] as List<dynamic>?)
          ?.map((e) => BossSkill.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  rewards:
      (json['rewards'] as Map<String, dynamic>?)?.map(
        (k, e) => MapEntry(k, (e as num).toInt()),
      ) ??
      const {},
);

Map<String, dynamic> _$WorldBossToJson(WorldBoss instance) => <String, dynamic>{
  'bossId': instance.bossId,
  'name': instance.name,
  'description': instance.description,
  'level': instance.level,
  'maxHealth': instance.maxHealth,
  'currentHealth': instance.currentHealth,
  'attack': instance.attack,
  'defense': instance.defense,
  'imagePath': instance.imagePath,
  'spawnTime': instance.spawnTime.toIso8601String(),
  'defeatTime': instance.defeatTime?.toIso8601String(),
  'skills': instance.skills,
  'rewards': instance.rewards,
};

BossSkill _$BossSkillFromJson(Map<String, dynamic> json) => BossSkill(
  skillId: json['skillId'] as String,
  name: json['name'] as String,
  description: json['description'] as String,
  damage: (json['damage'] as num).toInt(),
  cooldown: (json['cooldown'] as num).toInt(),
  targetType: $enumDecode(_$SkillTargetTypeEnumMap, json['targetType']),
);

Map<String, dynamic> _$BossSkillToJson(BossSkill instance) => <String, dynamic>{
  'skillId': instance.skillId,
  'name': instance.name,
  'description': instance.description,
  'damage': instance.damage,
  'cooldown': instance.cooldown,
  'targetType': _$SkillTargetTypeEnumMap[instance.targetType]!,
};

const _$SkillTargetTypeEnumMap = {
  SkillTargetType.single: 'single',
  SkillTargetType.area: 'area',
  SkillTargetType.all: 'all',
  SkillTargetType.random: 'random',
  SkillTargetType.self: 'self',
};

PlayerDamageRecord _$PlayerDamageRecordFromJson(Map<String, dynamic> json) =>
    PlayerDamageRecord(
      playerId: json['playerId'] as String,
      playerName: json['playerName'] as String,
      level: (json['level'] as num).toInt(),
      totalDamage: (json['totalDamage'] as num?)?.toInt() ?? 0,
      hitCount: (json['hitCount'] as num?)?.toInt() ?? 0,
      lastHitTime: DateTime.parse(json['lastHitTime'] as String),
    );

Map<String, dynamic> _$PlayerDamageRecordToJson(PlayerDamageRecord instance) =>
    <String, dynamic>{
      'playerId': instance.playerId,
      'playerName': instance.playerName,
      'level': instance.level,
      'totalDamage': instance.totalDamage,
      'hitCount': instance.hitCount,
      'lastHitTime': instance.lastHitTime.toIso8601String(),
    };

WorldBossBattle _$WorldBossBattleFromJson(Map<String, dynamic> json) =>
    WorldBossBattle(
      battleId: json['battleId'] as String,
      boss: WorldBoss.fromJson(json['boss'] as Map<String, dynamic>),
      damageRecords:
          (json['damageRecords'] as List<dynamic>?)
              ?.map(
                (e) => PlayerDamageRecord.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] == null
          ? null
          : DateTime.parse(json['endTime'] as String),
      isActive: json['isActive'] as bool? ?? true,
    );

Map<String, dynamic> _$WorldBossBattleToJson(WorldBossBattle instance) =>
    <String, dynamic>{
      'battleId': instance.battleId,
      'boss': instance.boss,
      'damageRecords': instance.damageRecords,
      'startTime': instance.startTime.toIso8601String(),
      'endTime': instance.endTime?.toIso8601String(),
      'isActive': instance.isActive,
    };
