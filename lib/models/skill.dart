import 'package:json_annotation/json_annotation.dart';

part 'skill.g.dart';

@JsonSerializable()
class Skill {
  final String id;
  final String name;
  final String description;
  final String type; // 'attack', 'buff', 'heal'
  final int cooldown; // CD时间（秒）
  final int cost; // 消耗（灵力点数）
  final double damageMultiplier; // 伤害倍率
  final double? healAmount; // 治疗量
  final Map<String, double>? buffEffects; // buff效果
  final int duration; // 持续时间（秒）
  final String element; // 元素类型：'thunder', 'spirit', 'fire', 'heal', 'metal'

  Skill({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.cooldown,
    required this.cost,
    this.damageMultiplier = 1.0,
    this.healAmount,
    this.buffEffects,
    this.duration = 0,
    required this.element,
  });

  factory Skill.fromJson(Map<String, dynamic> json) => _$SkillFromJson(json);
  Map<String, dynamic> toJson() => _$SkillToJson(this);

  // 预定义技能
  static final List<Skill> allSkills = [
    Skill(
      id: 'thunder_breath',
      name: '聚气诀',
      description: '聚集天地灵气，提升攻击力和攻击速度',
      type: 'buff',
      cooldown: 120,
      cost: 0,
      buffEffects: {'attack': 1.5, 'attack_speed': 1.3},
      duration: 30,
      element: 'thunder',
    ),
    Skill(
      id: 'spirit_strike',
      name: '灵力冲击',
      description: '凝聚灵力进行强力攻击，造成150%伤害',
      type: 'attack',
      cooldown: 8,
      cost: 0,
      damageMultiplier: 1.5,
      element: 'spirit',
    ),
    Skill(
      id: 'flame_burst',
      name: '烈焰爆发',
      description: '释放强大的火焰攻击，造成300%伤害并灼烧敌人',
      type: 'attack',
      cooldown: 15,
      cost: 0,
      damageMultiplier: 3.0,
      element: 'fire',
    ),
    Skill(
      id: 'meditation',
      name: '冥想术',
      description: '通过冥想快速恢复50%生命值',
      type: 'heal',
      cooldown: 30,
      cost: 0,
      healAmount: 0.5,
      element: 'heal',
    ),
    Skill(
      id: 'iron_body',
      name: '金刚不坏身',
      description: '强化身体，提升200%防御力和50%最大生命值',
      type: 'buff',
      cooldown: 60,
      cost: 0,
      buffEffects: {'defense': 3.0, 'max_health': 1.5},
      duration: 20,
      element: 'metal',
    ),
  ];

  static Skill? getSkillById(String id) {
    try {
      return allSkills.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }
}

// 技能冷却状态
class SkillCooldown {
  final String skillId;
  DateTime lastUsed;

  SkillCooldown({
    required this.skillId,
    required this.lastUsed,
  });

  bool isReady(int cooldownSeconds) {
    final now = DateTime.now();
    final elapsed = now.difference(lastUsed).inSeconds;
    return elapsed >= cooldownSeconds;
  }

  int remainingSeconds(int cooldownSeconds) {
    final now = DateTime.now();
    final elapsed = now.difference(lastUsed).inSeconds;
    return (cooldownSeconds - elapsed).clamp(0, cooldownSeconds);
  }
}
