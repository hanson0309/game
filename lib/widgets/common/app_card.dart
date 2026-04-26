import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// 通用卡片组件 - 支持多种样式和交互
class AppCard extends StatefulWidget {
  final Widget child;
  final AppCardType type;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final double? width;
  final double? height;
  final Color? customColor;
  final List<BoxShadow>? customShadow;
  final BorderRadius? customRadius;
  final Border? customBorder;
  final bool showHoverEffect;

  const AppCard({
    super.key,
    required this.child,
    this.type = AppCardType.elevated,
    this.onTap,
    this.padding,
    this.width,
    this.height,
    this.customColor,
    this.customShadow,
    this.customRadius,
    this.customBorder,
    this.showHoverEffect = true,
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.cardHover,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: AppDurations.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap != null && widget.showHoverEffect) {
      setState(() => _isHovered = true);
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onTap != null && widget.showHoverEffect) {
      setState(() => _isHovered = false);
      _controller.reverse();
    }
  }

  void _handleTapCancel() {
    if (widget.onTap != null && widget.showHoverEffect) {
      setState(() => _isHovered = false);
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardStyle = _getCardStyle();

    Widget card = Container(
      width: widget.width,
      height: widget.height,
      padding: widget.padding ?? AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: widget.customColor ?? cardStyle.backgroundColor,
        borderRadius: widget.customRadius ?? cardStyle.borderRadius,
        border: widget.customBorder ?? cardStyle.border,
        boxShadow: widget.customShadow ?? (_isHovered ? cardStyle.hoverShadow : cardStyle.boxShadow),
        gradient: cardStyle.gradient,
      ),
      child: widget.child,
    );

    if (widget.onTap != null) {
      card = GestureDetector(
        onTapDown: _handleTapDown,
        onTapUp: _handleTapUp,
        onTapCancel: _handleTapCancel,
        onTap: widget.onTap,
        child: card,
      );
    }

    if (widget.showHoverEffect && widget.onTap != null) {
      return ScaleTransition(
        scale: _scaleAnimation,
        child: card,
      );
    }

    return card;
  }

  _CardStyle _getCardStyle() {
    switch (widget.type) {
      case AppCardType.elevated:
        return _CardStyle(
          backgroundColor: AppColors.primaryMid,
          borderRadius: AppRadius.card,
          boxShadow: AppShadows.card,
          hoverShadow: AppShadows.cardHover,
        );
      case AppCardType.outlined:
        return _CardStyle(
          backgroundColor: Colors.transparent,
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.border, width: 1),
          boxShadow: AppShadows.none,
          hoverShadow: AppShadows.small,
        );
      case AppCardType.filled:
        return _CardStyle(
          backgroundColor: AppColors.primaryLight,
          borderRadius: AppRadius.card,
          boxShadow: AppShadows.none,
          hoverShadow: AppShadows.small,
        );
      case AppCardType.glass:
        return _CardStyle(
          backgroundColor: AppColors.primaryMid.withOpacity(0.6),
          borderRadius: AppRadius.card,
          border: Border.all(color: AppColors.borderLight.withOpacity(0.3), width: 1),
          boxShadow: AppShadows.medium,
          hoverShadow: AppShadows.large,
        );
    }
  }
}

class _CardStyle {
  final Color backgroundColor;
  final BorderRadius borderRadius;
  final Border? border;
  final List<BoxShadow> boxShadow;
  final List<BoxShadow> hoverShadow;
  final Gradient? gradient;

  _CardStyle({
    required this.backgroundColor,
    required this.borderRadius,
    this.border,
    required this.boxShadow,
    required this.hoverShadow,
    this.gradient,
  });
}

enum AppCardType {
  elevated,
  outlined,
  filled,
  glass,
}

/// 稀有度卡片 - 带稀有度边框和发光效果
class RarityCard extends StatelessWidget {
  final Widget child;
  final String rarity;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final double? width;
  final double? height;
  final bool showColorBar;
  final bool showGlow;

  const RarityCard({
    super.key,
    required this.child,
    required this.rarity,
    this.onTap,
    this.padding,
    this.width,
    this.height,
    this.showColorBar = true,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final rarityColor = AppColors.getRarityColor(rarity);
    final rarityGlow = showGlow ? AppShadows.getRarityGlow(rarity) : AppShadows.none;

    return AppCard(
      type: AppCardType.elevated,
      onTap: onTap,
      padding: EdgeInsets.zero,
      width: width,
      height: height,
      customBorder: Border.all(color: rarityColor.withOpacity(0.5), width: 1.5),
      customShadow: [...AppShadows.card, ...rarityGlow],
      child: Stack(
        children: [
          if (showColorBar)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: rarityColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppRadius.md),
                    bottomLeft: Radius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
          Padding(
            padding: padding ?? AppSpacing.cardPadding,
            child: child,
          ),
        ],
      ),
    );
  }
}

/// 境界卡片 - 带境界边框和发光效果
class RealmCard extends StatelessWidget {
  final Widget child;
  final int realmLevel;
  final VoidCallback? onTap;
  final EdgeInsets? padding;
  final double? width;
  final double? height;
  final bool showColorBar;
  final bool showGlow;

  const RealmCard({
    super.key,
    required this.child,
    required this.realmLevel,
    this.onTap,
    this.padding,
    this.width,
    this.height,
    this.showColorBar = true,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final realmColor = AppColors.getRealmColor(realmLevel);
    final realmGlow = showGlow ? AppShadows.getRealmGlow(realmLevel) : AppShadows.none;

    return AppCard(
      type: AppCardType.elevated,
      onTap: onTap,
      padding: EdgeInsets.zero,
      width: width,
      height: height,
      customBorder: Border.all(color: realmColor.withOpacity(0.5), width: 1.5),
      customShadow: [...AppShadows.card, ...realmGlow],
      child: Stack(
        children: [
          if (showColorBar)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: realmColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(AppRadius.md),
                    bottomLeft: Radius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
          Padding(
            padding: padding ?? AppSpacing.cardPadding,
            child: child,
          ),
        ],
      ),
    );
  }
}

/// 信息卡片 - 带图标和标题的卡片
class InfoCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? backgroundColor;

  const InfoCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      type: AppCardType.elevated,
      onTap: onTap,
      customColor: backgroundColor,
      child: Row(
        children: [
          if (icon != null) ...[
            Container(
              padding: AppSpacing.paddingSm,
              decoration: BoxDecoration(
                color: (iconColor ?? AppColors.goldPrimary).withOpacity(0.2),
                borderRadius: AppRadius.radiusSm,
              ),
              child: Icon(
                icon,
                color: iconColor ?? AppColors.goldPrimary,
                size: 24,
              ),
            ),
            AppSpacing.hGapMd,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTextStyles.h3),
                if (subtitle != null) ...[
                  AppSpacing.gapXs,
                  Text(subtitle!, style: AppTextStyles.bodySmall),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            AppSpacing.hGapMd,
            trailing!,
          ],
        ],
      ),
    );
  }
}
