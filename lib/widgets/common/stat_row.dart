import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'app_progress_bar.dart';

/// 属性行组件 - 显示单个属性（图标 + 名称 + 数值）
class StatRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final String? iconPath; // 新增：图片路径
  final Color? iconColor;
  final Color? valueColor;
  final String? bonus;
  final bool showSeparator;

  const StatRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconPath,
    this.iconColor,
    this.valueColor,
    this.bonus,
    this.showSeparator = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: AppSpacing.verticalSm,
          child: Row(
            children: [
              if (iconPath != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Image.asset(
                    iconPath!,
                    width: 20,
                    height: 20,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(
                        icon ?? Icons.star,
                        color: iconColor ?? AppColors.goldPrimary,
                        size: 20,
                      );
                    },
                  ),
                ),
                AppSpacing.hGapSm,
              ] else if (icon != null) ...[
                Icon(
                  icon,
                  color: iconColor ?? AppColors.goldPrimary,
                  size: 20,
                ),
                AppSpacing.hGapSm,
              ],
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                value,
                style: AppTextStyles.numberMedium.copyWith(
                  color: valueColor ?? AppColors.textPrimary,
                ),
              ),
              if (bonus != null) ...[
                AppSpacing.hGapXs,
                Text(
                  bonus!,
                  style: AppTextStyles.bonusPositive,
                ),
              ],
            ],
          ),
        ),
        if (showSeparator)
          Divider(
            color: AppColors.border,
            height: 1,
            thickness: 1,
          ),
      ],
    );
  }
}

/// 属性面板组件 - 显示多个属性
class StatPanel extends StatelessWidget {
  final List<StatItem> stats;
  final String? title;
  final EdgeInsets? padding;

  const StatPanel({
    super.key,
    required this.stats,
    this.title,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: AppColors.primaryMid,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Text(
              title!,
              style: AppTextStyles.h3,
            ),
            AppSpacing.gapMd,
          ],
          ...stats.asMap().entries.map((entry) {
            final index = entry.key;
            final stat = entry.value;
            return StatRow(
              label: stat.label,
              value: stat.value,
              icon: stat.icon,
              iconColor: stat.iconColor,
              valueColor: stat.valueColor,
              bonus: stat.bonus,
              showSeparator: index < stats.length - 1,
            );
          }),
        ],
      ),
    );
  }
}

/// 属性项数据类
class StatItem {
  final String label;
  final String value;
  final IconData? icon;
  final Color? iconColor;
  final Color? valueColor;
  final String? bonus;

  const StatItem({
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.valueColor,
    this.bonus,
  });
}

/// 属性卡片组件 - 单个属性的卡片展示
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statColor = color ?? AppColors.goldPrimary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: AppSpacing.cardPadding,
        decoration: BoxDecoration(
          color: AppColors.primaryMid,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: AppShadows.small,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: AppSpacing.paddingSm,
              decoration: BoxDecoration(
                color: statColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: statColor,
                size: 32,
              ),
            ),
            AppSpacing.gapSm,
            Text(
              value,
              style: AppTextStyles.numberLarge.copyWith(color: statColor),
            ),
            AppSpacing.gapXs,
            Text(
              label,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

/// 对比属性行 - 显示变化前后的属性
class CompareStatRow extends StatelessWidget {
  final String label;
  final String oldValue;
  final String newValue;
  final IconData? icon;
  final Color? iconColor;

  const CompareStatRow({
    super.key,
    required this.label,
    required this.oldValue,
    required this.newValue,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final isIncrease = _parseValue(newValue) > _parseValue(oldValue);
    final arrowIcon = isIncrease ? Icons.arrow_upward : Icons.arrow_downward;
    final arrowColor = isIncrease ? AppColors.success : AppColors.danger;

    return Padding(
      padding: AppSpacing.verticalSm,
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              color: iconColor ?? AppColors.goldPrimary,
              size: 20,
            ),
            AppSpacing.hGapSm,
          ],
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            oldValue,
            style: AppTextStyles.numberSmall.copyWith(
              color: AppColors.textTertiary,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          AppSpacing.hGapSm,
          Icon(
            arrowIcon,
            color: arrowColor,
            size: 16,
          ),
          AppSpacing.hGapSm,
          Text(
            newValue,
            style: AppTextStyles.numberMedium.copyWith(
              color: arrowColor,
            ),
          ),
        ],
      ),
    );
  }

  double _parseValue(String value) {
    final numStr = value.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(numStr) ?? 0;
  }
}

/// 进度属性行 - 带进度条的属性显示
class ProgressStatRow extends StatelessWidget {
  final String label;
  final double currentValue;
  final double maxValue;
  final IconData? icon;
  final Color? iconColor;
  final AppProgressBarType progressType;
  final bool showGlow;

  const ProgressStatRow({
    super.key,
    required this.label,
    required this.currentValue,
    required this.maxValue,
    this.icon,
    this.iconColor,
    this.progressType = AppProgressBarType.primary,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxValue > 0 ? currentValue / maxValue : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                color: iconColor ?? AppColors.goldPrimary,
                size: 20,
              ),
              AppSpacing.hGapSm,
            ],
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              '${currentValue.toStringAsFixed(0)}/${maxValue.toStringAsFixed(0)}',
              style: AppTextStyles.numberSmall,
            ),
          ],
        ),
        AppSpacing.gapXs,
        AppProgressBar(
          value: progress,
          height: 6,
          type: progressType,
          showGlow: showGlow,
        ),
      ],
    );
  }
}

/// 网格属性显示 - 多列属性展示
class StatGrid extends StatelessWidget {
  final List<StatGridItem> items;
  final int crossAxisCount;
  final double spacing;

  const StatGrid({
    super.key,
    required this.items,
    this.crossAxisCount = 2,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: spacing,
        mainAxisSpacing: spacing,
        childAspectRatio: 1.5,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return StatCard(
          label: item.label,
          value: item.value,
          icon: item.icon,
          color: item.color,
          onTap: item.onTap,
        );
      },
    );
  }
}

/// 网格属性项数据类
class StatGridItem {
  final String label;
  final String value;
  final IconData icon;
  final Color? color;
  final VoidCallback? onTap;

  const StatGridItem({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.onTap,
  });
}
