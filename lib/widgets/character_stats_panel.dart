import 'package:flutter/material.dart';
import '../models/player.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import '../utils/game_icons.dart';
import 'common/stat_row.dart';
import 'common/app_progress_bar.dart';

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
      padding: AppSpacing.only(left: 20, right: 20, top: 8, bottom: 20),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildAttributesSection(),
            AppSpacing.gapMd,
            _buildCultivationSection(),
            AppSpacing.gapMd,
            _buildResourcesSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildAttributesSection() {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryLight.withValues(alpha: 0.6),
            AppColors.primaryMid.withValues(alpha: 0.4),
          ],
        ),
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppShadows.small,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('属性', style: AppTextStyles.h3),
          AppSpacing.gapMd,
          _buildEnhancedAttributeRow(
            '攻击力',
            player.actualAttack,
            gameProvider.equipmentAttackBonus.toDouble(),
            AppColors.flameRed,
            Icons.local_fire_department,
            GameIcons.getAttributeIcon('attack'),
          ),
          _buildEnhancedAttributeRow(
            '防御力',
            player.actualDefense,
            gameProvider.equipmentDefenseBonus.toDouble(),
            AppColors.spiritBlue,
            Icons.shield,
            GameIcons.getAttributeIcon('defense'),
          ),
          _buildEnhancedAttributeRow(
            '生命值',
            player.actualMaxHealth,
            gameProvider.equipmentHealthBonus.toDouble(),
            AppColors.jadeGreen,
            Icons.favorite,
            GameIcons.getAttributeIcon('health'),
          ),
          _buildEnhancedAttributeRow(
            '法力值',
            player.actualMaxMana,
            gameProvider.equipmentManaBonus.toDouble(),
            AppColors.spiritBlue,
            Icons.auto_awesome,
            GameIcons.getAttributeIcon('mana'),
          ),
        ],
      ),
    );
  }

  Widget _buildCultivationSection() {
    final realmColor = AppColors.getRealmColor(player.level);

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            realmColor.withValues(alpha: 0.2),
            realmColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: AppRadius.card,
        border: Border.all(color: realmColor.withValues(alpha: 0.3)),
        boxShadow: AppShadows.getRealmGlow(player.level),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('修炼', style: AppTextStyles.h3),
          AppSpacing.gapMd,
          StatRow(
            label: '境界',
            value: player.fullRealmName,
            icon: Icons.stars,
            iconColor: realmColor,
            valueColor: realmColor,
            showSeparator: true,
          ),
          StatRow(
            label: '等级',
            value: 'Lv.${player.level}',
            icon: Icons.trending_up,
            iconColor: AppColors.goldPrimary,
            valueColor: AppColors.goldPrimary,
            showSeparator: true,
          ),
          StatRow(
            label: '经验',
            value: '${player.currentExp.toStringAsFixed(0)}/${player.expToNextLevel.toStringAsFixed(0)}',
            icon: Icons.emoji_events,
            iconColor: AppColors.goldLight,
            valueColor: AppColors.goldLight,
            showSeparator: false,
          ),
          AppSpacing.gapSm,
          AppProgressBar(
            value: player.levelProgress,
            height: 8,
            type: AppProgressBarType.exp,
            showGlow: true,
          ),
        ],
      ),
    );
  }

  Widget _buildResourcesSection() {
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.goldPrimary.withValues(alpha: 0.2),
            AppColors.goldPrimary.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.goldPrimary.withValues(alpha: 0.3)),
        boxShadow: AppShadows.goldGlowSoft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('资源', style: AppTextStyles.h3),
          AppSpacing.gapMd,
          StatRow(
            label: '灵石',
            value: player.spiritStones.toString(),
            icon: Icons.diamond,
            iconColor: AppColors.goldPrimary,
            valueColor: AppColors.goldPrimary,
            showSeparator: false,
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedAttributeRow(
    String label,
    double baseValue,
    double equipmentBonus,
    Color valueColor,
    IconData icon,
    String? iconPath,
  ) {
    final totalValue = baseValue + equipmentBonus;
    final bonusText = equipmentBonus > 0 ? '+${equipmentBonus.toStringAsFixed(0)}' : null;

    return StatRow(
      label: label,
      value: totalValue.toStringAsFixed(0),
      icon: icon,
      iconPath: iconPath,
      iconColor: valueColor,
      valueColor: valueColor,
      bonus: bonusText,
      showSeparator: true,
    );
  }
}
