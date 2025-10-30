import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'world_boss.g.dart';

/// 世界BOSS数据模型
@JsonSerializable()
class WorldBoss {
  final String bossId;
  final String name;
  final String description;
  final int level;
  final int maxHealth;
  int currentHealth;
  final int attack;
  final int defense;
  final String imagePath;
  final DateTime spawnTime;
  final DateTime? defeatTime;
  final List<BossSkill> skills;
  final Map<String, int> rewards; // 基础奖励
  
  WorldBoss({
    required this.bossId,
    required this.name,
    required this.description,
    required this.level,
    required this.maxHealth,
    required this.currentHealth,
    required this.attack,
    required this.defense,
    required this.imagePath,
    required this.spawnTime,
    this.defeatTime,
    this.skills = const [],
    this.rewards = const {},
  });

  factory WorldBoss.fromJson(Map<String, dynamic> json) => _$WorldBossFromJson(json);
  Map<String, dynamic> toJson() => _$WorldBossToJson(this);

  /// 是否存活
  bool get isAlive => currentHealth > 0;

  /// 血量百分比
  double get healthPercentage => currentHealth / maxHealth;

  /// 预定义的世界BOSS列表
  static final List<WorldBoss> predefinedBosses = [
    WorldBoss(
      bossId: 'boss_ancient_dragon',
      name: '远古神龙',
      description: '沉睡万年的远古神龙，拥有毁天灭地的力量',
      level: 50,
      maxHealth: 1000000,
      currentHealth: 1000000,
      attack: 5000,
      defense: 2000,
      imagePath: 'assets/images/bosses/dragon.png',
      spawnTime: DateTime.now(),
      skills: [
        BossSkill(
          skillId: 'dragon_breath',
          name: '龙息吐息',
          description: '喷出炽热的龙息，对所有玩家造成伤害',
          damage: 3000,
          cooldown: 10,
          targetType: SkillTargetType.all,
        ),
        BossSkill(
          skillId: 'tail_sweep',
          name: '神龙摆尾',
          description: '横扫尾巴，击退周围玩家',
          damage: 2000,
          cooldown: 5,
          targetType: SkillTargetType.area,
        ),
      ],
      rewards: {
        'exp': 50000,
        'spiritStones': 10000,
        'items': 5,
      },
    ),
    WorldBoss(
      bossId: 'boss_demon_lord',
      name: '魔界之主',
      description: '来自魔界的恐怖存在，掌控黑暗力量',
      level: 60,
      maxHealth: 1500000,
      currentHealth: 1500000,
      attack: 6000,
      defense: 2500,
      imagePath: 'assets/images/bosses/demon.png',
      spawnTime: DateTime.now(),
      skills: [
        BossSkill(
          skillId: 'dark_curse',
          name: '黑暗诅咒',
          description: '释放诅咒，持续降低玩家防御',
          damage: 1500,
          cooldown: 8,
          targetType: SkillTargetType.random,
        ),
        BossSkill(
          skillId: 'soul_drain',
          name: '灵魂汲取',
          description: '吸取玩家生命力恢复自身',
          damage: 2500,
          cooldown: 15,
          targetType: SkillTargetType.single,
        ),
      ],
      rewards: {
        'exp': 75000,
        'spiritStones': 15000,
        'items': 8,
      },
    ),
    WorldBoss(
      bossId: 'boss_phoenix',
      name: '不死火凤',
      description: '涅槃重生的神鸟，掌控火焰与重生之力',
      level: 70,
      maxHealth: 2000000,
      currentHealth: 2000000,
      attack: 7000,
      defense: 3000,
      imagePath: 'assets/images/bosses/phoenix.png',
      spawnTime: DateTime.now(),
      skills: [
        BossSkill(
          skillId: 'flame_storm',
          name: '烈焰风暴',
          description: '召唤火焰风暴，灼烧所有敌人',
          damage: 4000,
          cooldown: 12,
          targetType: SkillTargetType.all,
        ),
        BossSkill(
          skillId: 'rebirth',
          name: '涅槃重生',
          description: '血量降至30%时触发，恢复50%生命值（仅一次）',
          damage: 0,
          cooldown: 999,
          targetType: SkillTargetType.self,
        ),
      ],
      rewards: {
        'exp': 100000,
        'spiritStones': 20000,
        'items': 10,
      },
    ),
  ];

  /// 根据ID获取BOSS
  static WorldBoss? getBossById(String bossId) {
    try {
      return predefinedBosses.firstWhere((boss) => boss.bossId == bossId);
    } catch (e) {
      return null;
    }
  }
}

/// BOSS技能目标类型
enum SkillTargetType {
  single,   // 单体
  area,     // 范围
  all,      // 全体
  random,   // 随机
  self,     // 自身
}

/// BOSS技能
@JsonSerializable()
class BossSkill {
  final String skillId;
  final String name;
  final String description;
  final int damage;
  final int cooldown;
  final SkillTargetType targetType;

  BossSkill({
    required this.skillId,
    required this.name,
    required this.description,
    required this.damage,
    required this.cooldown,
    required this.targetType,
  });

  factory BossSkill.fromJson(Map<String, dynamic> json) => _$BossSkillFromJson(json);
  Map<String, dynamic> toJson() => _$BossSkillToJson(this);

  /// 获取技能图标
  IconData get icon {
    switch (targetType) {
      case SkillTargetType.single:
        return Icons.person;
      case SkillTargetType.area:
        return Icons.blur_circular;
      case SkillTargetType.all:
        return Icons.groups;
      case SkillTargetType.random:
        return Icons.shuffle;
      case SkillTargetType.self:
        return Icons.self_improvement;
    }
  }

  /// 获取技能颜色
  Color get color {
    switch (targetType) {
      case SkillTargetType.single:
        return Colors.red;
      case SkillTargetType.area:
        return Colors.orange;
      case SkillTargetType.all:
        return Colors.purple;
      case SkillTargetType.random:
        return Colors.blue;
      case SkillTargetType.self:
        return Colors.green;
    }
  }
}

/// 玩家伤害记录
@JsonSerializable()
class PlayerDamageRecord {
  final String playerId;
  final String playerName;
  final int level;
  int totalDamage;
  int hitCount;
  DateTime lastHitTime;

  PlayerDamageRecord({
    required this.playerId,
    required this.playerName,
    required this.level,
    this.totalDamage = 0,
    this.hitCount = 0,
    required this.lastHitTime,
  });

  factory PlayerDamageRecord.fromJson(Map<String, dynamic> json) => _$PlayerDamageRecordFromJson(json);
  Map<String, dynamic> toJson() => _$PlayerDamageRecordToJson(this);

  /// 平均伤害
  double get averageDamage => hitCount > 0 ? totalDamage / hitCount : 0;
}

/// 世界BOSS战斗状态
@JsonSerializable()
class WorldBossBattle {
  final String battleId;
  final WorldBoss boss;
  final List<PlayerDamageRecord> damageRecords;
  final DateTime startTime;
  DateTime? endTime;
  bool isActive;
  
  WorldBossBattle({
    required this.battleId,
    required this.boss,
    this.damageRecords = const [],
    required this.startTime,
    this.endTime,
    this.isActive = true,
  });

  factory WorldBossBattle.fromJson(Map<String, dynamic> json) => _$WorldBossBattleFromJson(json);
  Map<String, dynamic> toJson() => _$WorldBossBattleToJson(this);

  /// 获取伤害排行榜（前10名）
  List<PlayerDamageRecord> get topDamagers {
    final sorted = List<PlayerDamageRecord>.from(damageRecords);
    sorted.sort((a, b) => b.totalDamage.compareTo(a.totalDamage));
    return sorted.take(10).toList();
  }

  /// 获取总伤害
  int get totalDamage {
    return damageRecords.fold(0, (sum, record) => sum + record.totalDamage);
  }

  /// 获取参与人数
  int get participantCount => damageRecords.length;
}
