import 'package:json_annotation/json_annotation.dart';

part 'skill.g.dart';

@JsonSerializable()
class Skill {
  final String id;
  final String name;
  final String description;
  final String type; // 'attack', 'buff', 'heal'
  final int cooldown; // Cooldown time (seconds)
  final int cost; // Cost (spirit points)
  final double damageMultiplier; // Damage multiplier
  final double? healAmount; // Heal amount
  final Map<String, double>? buffEffects; // Buff effects
  final int duration; // Duration (seconds)
  final String element; // Element type: 'thunder', 'spirit', 'fire', 'heal', 'metal'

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

  // Predefined skills
  static final List<Skill> allSkills = [
    Skill(
      id: 'thunder_breath',
      name: 'Qi Gathering Art',
      description: 'Gather heaven and earth spiritual energy, increase attack and attack speed',
      type: 'buff',
      cooldown: 120,
      cost: 0,
      buffEffects: {'attack': 1.5, 'attack_speed': 1.3},
      duration: 30,
      element: 'thunder',
    ),
    Skill(
      id: 'spirit_strike',
      name: 'Spirit Strike',
      description: 'Condense spiritual energy for a powerful attack, dealing 150% damage',
      type: 'attack',
      cooldown: 8,
      cost: 0,
      damageMultiplier: 1.5,
      element: 'spirit',
    ),
    Skill(
      id: 'flame_burst',
      name: 'Flame Burst',
      description: 'Release powerful flame attack, dealing 300% damage and burning enemies',
      type: 'attack',
      cooldown: 15,
      cost: 0,
      damageMultiplier: 3.0,
      element: 'fire',
    ),
    Skill(
      id: 'meditation',
      name: 'Meditation',
      description: 'Quickly recover 50% health through meditation',
      type: 'heal',
      cooldown: 30,
      cost: 0,
      healAmount: 0.5,
      element: 'heal',
    ),
    Skill(
      id: 'iron_body',
      name: 'Indestructible Vajra Body',
      description: 'Strengthen body, increase defense by 200% and max health by 50%',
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

// Skill cooldown state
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
