import 'package:flutter/material.dart';
import '../models/player.dart';
import '../providers/game_provider.dart';

class CharacterStatsPanel extends StatelessWidget {
  final Player player;
  final GameProvider gameProvider;

  const CharacterStatsPanel({
    super.key,
    required this.player,
    required this.gameProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildAttributesSection(),
            const SizedBox(height: 12),
            _buildCultivationSection(),
            const SizedBox(height: 12),
            _buildResourcesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.withOpacity(0.1),
            Colors.purple.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.blue.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '属性',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildEnhancedAttributeRow('攻击力', player.actualAttack, gameProvider.equipmentAttackBonus.toDouble(), Colors.red, Icons.local_fire_department),
          _buildEnhancedAttributeRow('防御力', player.actualDefense, gameProvider.equipmentDefenseBonus.toDouble(), Colors.blue, Icons.shield),
          _buildEnhancedAttributeRow('生命值', player.actualMaxHealth, gameProvider.equipmentHealthBonus.toDouble(), Colors.green, Icons.favorite),
          _buildEnhancedAttributeRow('法力值', player.actualMaxMana, gameProvider.equipmentManaBonus.toDouble(), Colors.purple, Icons.auto_awesome),
        ],
      ),
    );
  }

  Widget _buildCultivationSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.cyan.withOpacity(0.1),
            Colors.teal.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.cyan.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '修炼',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildAttributeRow('境界', player.fullRealmName, Colors.cyan, Icons.stars),
          _buildAttributeRow('等级', 'Lv.${player.level}', Colors.amber, Icons.trending_up),
          _buildAttributeRow('经验', '${player.currentExp.toStringAsFixed(0)}/${player.expToNextLevel.toStringAsFixed(0)}', Colors.yellow, Icons.emoji_events),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: player.levelProgress,
              backgroundColor: Colors.grey.withOpacity(0.3),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResourcesSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.amber.withOpacity(0.1),
            Colors.orange.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.amber.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '资源',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildAttributeRow('灵石', player.spiritStones.toString(), Colors.amber, Icons.diamond),
        ],
      ),
    );
  }

  Widget _buildAttributeRow(String label, String value, Color valueColor, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: valueColor, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedAttributeRow(String label, double baseValue, double equipmentBonus, Color valueColor, IconData icon) {
    final totalValue = baseValue + equipmentBonus;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, color: valueColor, size: 18),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const Spacer(),
          if (equipmentBonus > 0) ...[
            Text(
              baseValue.toStringAsFixed(0),
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '+${equipmentBonus.toStringAsFixed(0)}',
              style: TextStyle(
                color: Colors.green.withOpacity(0.8),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '=${totalValue.toStringAsFixed(0)}',
              style: TextStyle(
                color: valueColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ] else
            Text(
              totalValue.toStringAsFixed(0),
              style: TextStyle(
                color: valueColor,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
        ],
      ),
    );
  }
}
