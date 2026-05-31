import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/cultivation_realm.dart';
import '../../utils/realm_localizer.dart';

/// 稀有度徽章组件 - 显示物品稀有度
class RarityBadge extends StatelessWidget {
  final String rarity;
  final RarityBadgeSize size;
  final bool showGlow;
  final bool showLabel;

  const RarityBadge({
    super.key,
    required this.rarity,
    this.size = RarityBadgeSize.medium,
    this.showGlow = true,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final rarityColor = AppColors.getRarityColor(rarity);
    final rarityGlow = showGlow ? AppShadows.getRarityGlow(rarity) : AppShadows.none;
    final badgeSize = _getBadgeSize();

    if (!showLabel) {
      return Container(
        width: badgeSize.dotSize,
        height: badgeSize.dotSize,
        decoration: BoxDecoration(
          color: rarityColor,
          shape: BoxShape.circle,
          boxShadow: rarityGlow,
        ),
      );
    }

    return Container(
      padding: badgeSize.padding,
      decoration: BoxDecoration(
        color: rarityColor.withOpacity(0.2),
        borderRadius: AppRadius.badge,
        border: Border.all(color: rarityColor, width: 1),
        boxShadow: rarityGlow,
      ),
      child: Text(
        _getRarityLabel(context),
        style: badgeSize.textStyle.copyWith(color: rarityColor),
      ),
    );
  }

  String _getRarityLabel(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (rarity.toLowerCase()) {
      case 'common':
        return l10n.equipment_rarity_common;
      case 'uncommon':
        return l10n.equipment_rarity_uncommon;
      case 'rare':
        return l10n.equipment_rarity_rare;
      case 'epic':
        return l10n.equipment_rarity_epic;
      case 'legendary':
        return l10n.equipment_rarity_legendary;
      case 'mythic':
        return l10n.equipment_rarity_mythic;
      default:
        return rarity;
    }
  }

  _BadgeSize _getBadgeSize() {
    switch (size) {
      case RarityBadgeSize.small:
        return _BadgeSize(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          textStyle: AppTextStyles.small,
          dotSize: 6,
        );
      case RarityBadgeSize.medium:
        return _BadgeSize(
          padding: AppSpacing.badgePadding,
          textStyle: AppTextStyles.label,
          dotSize: 8,
        );
      case RarityBadgeSize.large:
        return _BadgeSize(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: AppTextStyles.buttonSmall,
          dotSize: 10,
        );
    }
  }
}

class _BadgeSize {
  final EdgeInsets padding;
  final TextStyle textStyle;
  final double dotSize;

  _BadgeSize({
    required this.padding,
    required this.textStyle,
    required this.dotSize,
  });
}

enum RarityBadgeSize {
  small,
  medium,
  large,
}

/// 境界徽章组件 - 显示修炼境界
class RealmBadge extends StatelessWidget {
  final int realmLevel;
  final String? realmName;
  final RealmBadgeSize size;
  final bool showGlow;
  final bool showIcon;

  const RealmBadge({
    super.key,
    required this.realmLevel,
    this.realmName,
    this.size = RealmBadgeSize.medium,
    this.showGlow = true,
    this.showIcon = true,
  });

  @override
  Widget build(BuildContext context) {
    final realmColor = AppColors.getRealmColor(realmLevel);
    final realmGlow = showGlow ? AppShadows.getRealmGlow(realmLevel) : AppShadows.none;
    final badgeSize = _getBadgeSize();

    return Container(
      padding: badgeSize.padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            realmColor.withOpacity(0.3),
            realmColor.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.badge,
        border: Border.all(color: realmColor, width: 1.5),
        boxShadow: realmGlow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showIcon) ...[
            Icon(
              _getRealmIcon(),
              color: realmColor,
              size: badgeSize.iconSize,
            ),
            SizedBox(width: badgeSize.spacing),
          ],
          Text(
            realmName ?? _getRealmName(context),
            style: badgeSize.textStyle.copyWith(color: realmColor),
          ),
        ],
      ),
    );
  }

  String _getRealmName(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final realm = CultivationRealm.getRealmByLevel(realmLevel);
    return RealmLocalizer.getRealmName(l10n, realm.name);
  }

  IconData _getRealmIcon() {
    if (realmLevel <= 0) return Icons.person;
    if (realmLevel <= 1) return Icons.air;
    if (realmLevel <= 3) return Icons.circle;
    if (realmLevel <= 4) return Icons.child_care;
    if (realmLevel <= 5) return Icons.psychology;
    if (realmLevel <= 15) return Icons.auto_awesome;
    return Icons.stars;
  }

  _RealmBadgeSize _getBadgeSize() {
    switch (size) {
      case RealmBadgeSize.small:
        return _RealmBadgeSize(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          textStyle: AppTextStyles.small,
          iconSize: 12,
          spacing: 4,
        );
      case RealmBadgeSize.medium:
        return _RealmBadgeSize(
          padding: AppSpacing.badgePadding,
          textStyle: AppTextStyles.realmBadge,
          iconSize: 16,
          spacing: 6,
        );
      case RealmBadgeSize.large:
        return _RealmBadgeSize(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: AppTextStyles.button,
          iconSize: 20,
          spacing: 8,
        );
    }
  }
}

class _RealmBadgeSize {
  final EdgeInsets padding;
  final TextStyle textStyle;
  final double iconSize;
  final double spacing;

  _RealmBadgeSize({
    required this.padding,
    required this.textStyle,
    required this.iconSize,
    required this.spacing,
  });
}

enum RealmBadgeSize {
  small,
  medium,
  large,
}

/// 状态徽章组件 - 显示各种状态
class StatusBadge extends StatelessWidget {
  final String label;
  final StatusBadgeType type;
  final bool showDot;

  const StatusBadge({
    super.key,
    required this.label,
    this.type = StatusBadgeType.info,
    this.showDot = true,
  });

  @override
  Widget build(BuildContext context) {
    final badgeColor = _getBadgeColor();

    return Container(
      padding: AppSpacing.badgePadding,
      decoration: BoxDecoration(
        color: badgeColor.withOpacity(0.2),
        borderRadius: AppRadius.badge,
        border: Border.all(color: badgeColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showDot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
            ),
            AppSpacing.hGapXs,
          ],
          Text(
            label,
            style: AppTextStyles.label.copyWith(color: badgeColor),
          ),
        ],
      ),
    );
  }

  Color _getBadgeColor() {
    switch (type) {
      case StatusBadgeType.success:
        return AppColors.success;
      case StatusBadgeType.warning:
        return AppColors.warning;
      case StatusBadgeType.danger:
        return AppColors.danger;
      case StatusBadgeType.info:
        return AppColors.info;
      case StatusBadgeType.primary:
        return AppColors.goldPrimary;
    }
  }
}

enum StatusBadgeType {
  success,
  warning,
  danger,
  info,
  primary,
}

/// 数字徽章组件 - 显示数字（如未读消息数）
class NumberBadge extends StatelessWidget {
  final int count;
  final Color? color;
  final double size;
  final int maxCount;

  const NumberBadge({
    super.key,
    required this.count,
    this.color,
    this.size = 20,
    this.maxCount = 99,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    final badgeColor = color ?? AppColors.danger;
    final displayText = count > maxCount ? '$maxCount+' : count.toString();

    return Container(
      constraints: BoxConstraints(
        minWidth: size,
        minHeight: size,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(size / 2),
        boxShadow: AppShadows.customGlow(
          color: badgeColor,
          blurRadius: 8,
          opacity: 0.6,
        ),
      ),
      child: Center(
        child: Text(
          displayText,
          style: AppTextStyles.small.copyWith(
            color: AppColors.textPrimary,
            fontSize: size * 0.5,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
