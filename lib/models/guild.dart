import 'package:json_annotation/json_annotation.dart';

part 'guild.g.dart';

/// 工会成员
@JsonSerializable()
class GuildMember {
  final String playerId;
  final String name;
  final String role; // leader, elder, member
  final DateTime joinTime;
  final int contribution;
  final DateTime lastActiveTime;

  GuildMember({
    required this.playerId,
    required this.name,
    required this.role,
    required this.joinTime,
    required this.contribution,
    required this.lastActiveTime,
  });

  factory GuildMember.fromJson(Map<String, dynamic> json) =>
      _$GuildMemberFromJson(json);

  Map<String, dynamic> toJson() => _$GuildMemberToJson(this);

  String get roleDisplay {
    switch (role) {
      case 'leader':
        return 'Leader';
      case 'elder':
        return 'Elder';
      default:
        return 'Member';
    }
  }
}

/// 工会仓库
@JsonSerializable()
class GuildTreasury {
  final int spiritStones;
  final List<Map<String, dynamic>> items;

  GuildTreasury({
    required this.spiritStones,
    required this.items,
  });

  factory GuildTreasury.fromJson(Map<String, dynamic> json) =>
      _$GuildTreasuryFromJson(json);

  Map<String, dynamic> toJson() => _$GuildTreasuryToJson(this);
}

/// 工会统计
@JsonSerializable()
class GuildStats {
  final int totalPower;
  final int weeklyActivity;

  GuildStats({
    required this.totalPower,
    required this.weeklyActivity,
  });

  factory GuildStats.fromJson(Map<String, dynamic> json) =>
      _$GuildStatsFromJson(json);

  Map<String, dynamic> toJson() => _$GuildStatsToJson(this);
}

/// 工会
@JsonSerializable()
class Guild {
  final String guildId;
  final String name;
  final int level;
  final int exp;
  final String leaderId;
  final List<GuildMember> members;
  final int maxMembers;
  final String announcement;
  final GuildTreasury treasury;
  final GuildStats stats;
  final DateTime createdAt;
  final DateTime updatedAt;

  Guild({
    required this.guildId,
    required this.name,
    required this.level,
    required this.exp,
    required this.leaderId,
    required this.members,
    required this.maxMembers,
    required this.announcement,
    required this.treasury,
    required this.stats,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Guild.fromJson(Map<String, dynamic> json) => _$GuildFromJson(json);

  Map<String, dynamic> toJson() => _$GuildToJson(this);

  /// 获取成员数量
  int get memberCount => members.length;

  /// 是否已满员
  bool get isFull => memberCount >= maxMembers;

  /// 获取会长
  GuildMember? get leader {
    try {
      return members.firstWhere((m) => m.role == 'leader');
    } catch (e) {
      return null;
    }
  }

  /// 检查玩家是否是会长
  bool isLeader(String playerId) => leaderId == playerId;

  /// 检查玩家是否是长老
  bool isElder(String playerId) {
    try {
      final member = members.firstWhere((m) => m.playerId == playerId);
      return member.role == 'elder';
    } catch (e) {
      return false;
    }
  }

  /// 检查玩家是否有管理权限
  bool hasAdminPermission(String playerId) {
    return isLeader(playerId) || isElder(playerId);
  }
}
