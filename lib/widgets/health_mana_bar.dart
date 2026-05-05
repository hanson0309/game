import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../models/player.dart';
import '../providers/game_provider.dart';
import '../theme/app_theme.dart';
import 'common/app_progress_bar.dart';

class HealthManaBar extends StatelessWidget {
  final Player player;
  final GameProvider gameProvider;

  const HealthManaBar({
    super.key,
    required this.player,
    required this.gameProvider,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryMid.withValues(alpha: 0.8),
            AppColors.primaryMid.withValues(alpha: 0.4),
          ],
        ),
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.small,
      ),
      child: Column(
        children: [
          _buildBar(
            l10n.character_health_bar,
            player.currentHealth,
            player.actualMaxHealth,
            Icons.favorite,
            AppProgressBarType.health,
          ),
          AppSpacing.gapSm,
          _buildBar(
            l10n.character_mana_bar,
            player.currentMana,
            player.actualMaxMana,
            Icons.water_drop,
            AppProgressBarType.mana,
          ),
        ],
      ),
    );
  }

  Widget _buildBar(
    String label,
    double current,
    double max,
    IconData icon,
    AppProgressBarType type,
  ) {
    final progress = max > 0 ? current / max : 0.0;
    final color = type == AppProgressBarType.health
        ? AppColors.jadeGreen
        : AppColors.spiritBlue;

    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        AppSpacing.hGapSm,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.caption,
                  ),
                  Text(
                    '${current.toInt()}/${max.toInt()}',
                    style: AppTextStyles.numberSmall.copyWith(color: color),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              AppProgressBar(
                value: progress,
                height: 8,
                type: type,
                showGlow: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
