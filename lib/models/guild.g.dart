// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guild.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GuildMember _$GuildMemberFromJson(Map<String, dynamic> json) => GuildMember(
  playerId: json['playerId'] as String,
  name: json['name'] as String,
  role: json['role'] as String,
  joinTime: DateTime.parse(json['joinTime'] as String),
  contribution: (json['contribution'] as num).toInt(),
  lastActiveTime: DateTime.parse(json['lastActiveTime'] as String),
);

Map<String, dynamic> _$GuildMemberToJson(GuildMember instance) =>
    <String, dynamic>{
      'playerId': instance.playerId,
      'name': instance.name,
      'role': instance.role,
      'joinTime': instance.joinTime.toIso8601String(),
      'contribution': instance.contribution,
      'lastActiveTime': instance.lastActiveTime.toIso8601String(),
    };

GuildTreasury _$GuildTreasuryFromJson(Map<String, dynamic> json) =>
    GuildTreasury(
      spiritStones: (json['spiritStones'] as num).toInt(),
      items: (json['items'] as List<dynamic>)
          .map((e) => e as Map<String, dynamic>)
          .toList(),
    );

Map<String, dynamic> _$GuildTreasuryToJson(GuildTreasury instance) =>
    <String, dynamic>{
      'spiritStones': instance.spiritStones,
      'items': instance.items,
    };

GuildStats _$GuildStatsFromJson(Map<String, dynamic> json) => GuildStats(
  totalPower: (json['totalPower'] as num).toInt(),
  weeklyActivity: (json['weeklyActivity'] as num).toInt(),
);

Map<String, dynamic> _$GuildStatsToJson(GuildStats instance) =>
    <String, dynamic>{
      'totalPower': instance.totalPower,
      'weeklyActivity': instance.weeklyActivity,
    };

Guild _$GuildFromJson(Map<String, dynamic> json) => Guild(
  guildId: json['guildId'] as String,
  name: json['name'] as String,
  level: (json['level'] as num).toInt(),
  exp: (json['exp'] as num).toInt(),
  leaderId: json['leaderId'] as String,
  members: (json['members'] as List<dynamic>)
      .map((e) => GuildMember.fromJson(e as Map<String, dynamic>))
      .toList(),
  maxMembers: (json['maxMembers'] as num).toInt(),
  announcement: json['announcement'] as String,
  treasury: GuildTreasury.fromJson(json['treasury'] as Map<String, dynamic>),
  stats: GuildStats.fromJson(json['stats'] as Map<String, dynamic>),
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$GuildToJson(Guild instance) => <String, dynamic>{
  'guildId': instance.guildId,
  'name': instance.name,
  'level': instance.level,
  'exp': instance.exp,
  'leaderId': instance.leaderId,
  'members': instance.members,
  'maxMembers': instance.maxMembers,
  'announcement': instance.announcement,
  'treasury': instance.treasury,
  'stats': instance.stats,
  'createdAt': instance.createdAt.toIso8601String(),
  'updatedAt': instance.updatedAt.toIso8601String(),
};
