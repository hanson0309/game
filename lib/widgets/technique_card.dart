import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../models/technique.dart';

class TechniqueCard extends StatelessWidget {
  final Technique? technique;
  final LearnedTechnique? learnedTechnique;
  final bool isLearned;
  final bool canAfford;
  final VoidCallback? onLearn;
  final VoidCallback? onUpgrade;

  const TechniqueCard({
    super.key,
    this.technique,
    this.learnedTechnique,
    required this.isLearned,
    this.canAfford = true,
    this.onLearn,
    this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tech = technique ?? learnedTechnique?.technique;
    if (tech == null) return const SizedBox.shrink();

    return Card(
      color: const Color(0xFF0f3460),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 功法名称和稀有度
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tech.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _getRarityColor(tech.rarity),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getTypeColor(tech.type),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _getTypeText(tech.type, l10n),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getRarityColor(tech.rarity).withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: _getRarityColor(tech.rarity),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              _getRarityText(tech.rarity, l10n),
                              style: TextStyle(
                                fontSize: 12,
                                color: _getRarityColor(tech.rarity),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isLearned && learnedTechnique != null) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Lv.${learnedTechnique!.level}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber,
                        ),
                      ),
                      Text(
                        '${learnedTechnique!.level}/${tech.maxLevel}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            
            const SizedBox(height: 12),
            
            // 功法描述
            Text(
              tech.description,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
                height: 1.4,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // 功法效果
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1a1a2e),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.technique_effect_label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (isLearned && learnedTechnique != null) ...[
                    ...learnedTechnique!.getCurrentEffects().entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _getEffectName(entry.key, l10n),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              _formatEffectValue(entry.key, entry.value),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ] else ...[
                    ...tech.baseEffects.entries.map(
                      (entry) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _getEffectName(entry.key, l10n),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              _formatEffectValue(entry.key, entry.value),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            const SizedBox(height: 12),
            
            // 升级进度条（仅已学会的功法显示）
            if (isLearned && learnedTechnique != null && learnedTechnique!.level < tech.maxLevel) ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.technique_upgrade_progress,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        '${learnedTechnique!.experience}/${learnedTechnique!.expToNextLevel}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: learnedTechnique!.levelProgress,
                    backgroundColor: const Color(0xFF1a1a2e),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                    minHeight: 6,
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
            
            // 操作按钮
            Row(
              children: [
                if (!isLearned) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: canAfford ? onLearn : null,
                      icon: const Icon(Icons.school, size: 16),
                      label: Text(l10n.technique_button_learn(tech.baseCost)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: canAfford
                            ? const Color(0xFFe94560)
                            : Colors.grey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ] else if (learnedTechnique != null && learnedTechnique!.level < tech.maxLevel) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: onUpgrade,
                      icon: const Icon(Icons.upgrade, size: 16),
                      label: Text(l10n.technique_button_upgrade((tech.baseCost * (tech.levelCostMultiplier * learnedTechnique!.level)).toInt())),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0f4c75),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.green),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            l10n.technique_max_level,
                            style: const TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getRarityColor(TechniqueRarity rarity) {
    switch (rarity) {
      case TechniqueRarity.common:
        return Colors.grey;
      case TechniqueRarity.rare:
        return Colors.blue;
      case TechniqueRarity.epic:
        return Colors.purple;
      case TechniqueRarity.legendary:
        return Colors.orange;
      case TechniqueRarity.mythic:
        return Colors.red;
    }
  }

  String _getRarityText(TechniqueRarity rarity, AppLocalizations l10n) {
    switch (rarity) {
      case TechniqueRarity.common:
        return l10n.technique_rarity_common;
      case TechniqueRarity.rare:
        return l10n.technique_rarity_rare;
      case TechniqueRarity.epic:
        return l10n.technique_rarity_epic;
      case TechniqueRarity.legendary:
        return l10n.technique_rarity_legendary;
      case TechniqueRarity.mythic:
        return l10n.technique_rarity_mythic;
    }
  }

  Color _getTypeColor(TechniqueType type) {
    switch (type) {
      case TechniqueType.cultivation:
        return Colors.green;
      case TechniqueType.combat:
        return Colors.red;
      case TechniqueType.support:
        return Colors.blue;
    }
  }

  String _getTypeText(TechniqueType type, AppLocalizations l10n) {
    switch (type) {
      case TechniqueType.cultivation:
        return l10n.technique_type_cultivation;
      case TechniqueType.combat:
        return l10n.technique_type_combat;
      case TechniqueType.support:
        return l10n.technique_type_support;
    }
  }

  String _getEffectName(String key, AppLocalizations l10n) {
    switch (key) {
      case 'cultivation_speed':
        return l10n.statistics_cultivation_speed;
      case 'exp_bonus':
        return l10n.statistics_exp_bonus;
      case 'mana_regen':
        return l10n.statistics_mana_regen;
      case 'health_regen':
        return l10n.statistics_health_regen;
      case 'damage_multiplier':
        return l10n.technique_effect_damage_multiplier;
      case 'defense_multiplier':
        return l10n.technique_effect_defense_multiplier;
      case 'health_multiplier':
        return l10n.technique_effect_health_multiplier;
      case 'mana_cost':
        return l10n.technique_effect_mana_cost;
      case 'burn_damage':
        return l10n.technique_effect_burn_damage;
      case 'damage_reduction':
        return l10n.statistics_damage_reduction;
      default:
        return key;
    }
  }

  String _formatEffectValue(String key, double value) {
    switch (key) {
      case 'cultivation_speed':
      case 'mana_regen':
      case 'health_regen':
      case 'damage_multiplier':
      case 'defense_multiplier':
      case 'health_multiplier':
        return '${(value * 100).toInt()}%';
      case 'exp_bonus':
      case 'burn_damage':
      case 'damage_reduction':
        return '+${(value * 100).toInt()}%';
      case 'mana_cost':
        return '${value.toInt()}';
      default:
        return value.toString();
    }
  }
}
