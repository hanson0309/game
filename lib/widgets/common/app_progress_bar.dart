import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// 通用进度条组件 - 支持多种样式和渐变
class AppProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final AppProgressBarType type;
  final bool showLabel;
  final String? labelText;
  final bool showPercentage;
  final bool showGlow;
  final Gradient? customGradient;
  final Color? customBackgroundColor;
  final BorderRadius? customRadius;

  const AppProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.type = AppProgressBarType.primary,
    this.showLabel = false,
    this.labelText,
    this.showPercentage = false,
    this.showGlow = false,
    this.customGradient,
    this.customBackgroundColor,
    this.customRadius,
  });

  @override
  Widget build(BuildContext context) {
    final clampedValue = value.clamp(0.0, 1.0);
    final progressStyle = _getProgressStyle();

    Widget progressBar = Container(
      height: height,
      decoration: BoxDecoration(
        color: customBackgroundColor ?? progressStyle.backgroundColor,
        borderRadius: customRadius ?? BorderRadius.circular(height / 2),
      ),
      child: Stack(
        children: [
          if (clampedValue > 0)
            FractionallySizedBox(
              widthFactor: clampedValue,
              child: Container(
                decoration: BoxDecoration(
                  gradient: customGradient ?? progressStyle.gradient,
                  borderRadius: customRadius ?? BorderRadius.circular(height / 2),
                  boxShadow: showGlow ? progressStyle.glow : null,
                ),
              ),
            ),
        ],
      ),
    );

    if (!showLabel && !showPercentage) {
      return progressBar;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabel || showPercentage)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (showLabel && labelText != null)
                  Text(
                    labelText!,
                    style: AppTextStyles.caption,
                  ),
                if (showPercentage)
                  Text(
                    '${(clampedValue * 100).toStringAsFixed(0)}%',
                    style: AppTextStyles.caption.copyWith(
                      color: progressStyle.labelColor,
                    ),
                  ),
              ],
            ),
          ),
        progressBar,
      ],
    );
  }

  _ProgressStyle _getProgressStyle() {
    switch (type) {
      case AppProgressBarType.primary:
        return _ProgressStyle(
          gradient: AppColors.gradientPrimary,
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.goldGlowSoft,
          labelColor: AppColors.goldPrimary,
        );
      case AppProgressBarType.health:
        return _ProgressStyle(
          gradient: AppColors.gradientHealth,
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.jadeGlow,
          labelColor: AppColors.jadeGreen,
        );
      case AppProgressBarType.mana:
        return _ProgressStyle(
          gradient: AppColors.gradientMana,
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.spiritBlueGlow,
          labelColor: AppColors.spiritBlue,
        );
      case AppProgressBarType.exp:
        return _ProgressStyle(
          gradient: AppColors.gradientExp,
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.goldGlowSoft,
          labelColor: AppColors.goldPrimary,
        );
      case AppProgressBarType.spiritual:
        return _ProgressStyle(
          gradient: AppColors.gradientSpiritual,
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.spiritualGlow,
          labelColor: const Color(0xFFa78bfa),
        );
    }
  }
}

class _ProgressStyle {
  final Gradient gradient;
  final Color backgroundColor;
  final List<BoxShadow> glow;
  final Color labelColor;

  _ProgressStyle({
    required this.gradient,
    required this.backgroundColor,
    required this.glow,
    required this.labelColor,
  });
}

enum AppProgressBarType {
  primary,
  health,
  mana,
  exp,
  spiritual,
}

/// 带数值的进度条 - 显示当前值/最大值
class ValueProgressBar extends StatelessWidget {
  final double currentValue;
  final double maxValue;
  final double height;
  final AppProgressBarType type;
  final bool showLabel;
  final String? labelText;
  final bool showGlow;
  final bool showFraction;

  const ValueProgressBar({
    super.key,
    required this.currentValue,
    required this.maxValue,
    this.height = 8,
    this.type = AppProgressBarType.primary,
    this.showLabel = true,
    this.labelText,
    this.showGlow = false,
    this.showFraction = true,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxValue > 0 ? currentValue / maxValue : 0.0;
    final displayCurrent = currentValue.toStringAsFixed(0);
    final displayMax = maxValue.toStringAsFixed(0);

    return AppProgressBar(
      value: progress,
      height: height,
      type: type,
      showLabel: showLabel,
      labelText: labelText,
      showGlow: showGlow,
      showPercentage: !showFraction,
      customRadius: BorderRadius.circular(height / 2),
    );
  }
}

/// 分段进度条 - 显示多个阶段
class SegmentedProgressBar extends StatelessWidget {
  final int currentSegment;
  final int totalSegments;
  final double height;
  final Color activeColor;
  final Color inactiveColor;
  final double spacing;

  const SegmentedProgressBar({
    super.key,
    required this.currentSegment,
    required this.totalSegments,
    this.height = 8,
    this.activeColor = AppColors.goldPrimary,
    this.inactiveColor = AppColors.primaryLight,
    this.spacing = 4,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(totalSegments, (index) {
        final isActive = index < currentSegment;
        return Expanded(
          child: Container(
            height: height,
            margin: EdgeInsets.only(
              right: index < totalSegments - 1 ? spacing : 0,
            ),
            decoration: BoxDecoration(
              color: isActive ? activeColor : inactiveColor,
              borderRadius: BorderRadius.circular(height / 2),
              boxShadow: isActive
                  ? AppShadows.customGlow(
                      color: activeColor,
                      blurRadius: 6,
                      opacity: 0.4,
                    )
                  : null,
            ),
          ),
        );
      }),
    );
  }
}

/// 环形进度条 - 圆形进度显示
class CircularProgressBar extends StatelessWidget {
  final double value;
  final double size;
  final double strokeWidth;
  final AppProgressBarType type;
  final Widget? child;
  final bool showGlow;

  const CircularProgressBar({
    super.key,
    required this.value,
    this.size = 100,
    this.strokeWidth = 8,
    this.type = AppProgressBarType.primary,
    this.child,
    this.showGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final clampedValue = value.clamp(0.0, 1.0);
    final progressStyle = _getProgressStyle();

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: showGlow ? progressStyle.glow : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: clampedValue,
              strokeWidth: strokeWidth,
              backgroundColor: progressStyle.backgroundColor,
              valueColor: AlwaysStoppedAnimation<Color>(
                progressStyle.color,
              ),
            ),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }

  _CircularProgressStyle _getProgressStyle() {
    switch (type) {
      case AppProgressBarType.primary:
        return _CircularProgressStyle(
          color: AppColors.goldPrimary,
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.goldGlowSoft,
        );
      case AppProgressBarType.health:
        return _CircularProgressStyle(
          color: AppColors.jadeGreen,
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.jadeGlow,
        );
      case AppProgressBarType.mana:
        return _CircularProgressStyle(
          color: AppColors.spiritBlue,
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.spiritBlueGlow,
        );
      case AppProgressBarType.exp:
        return _CircularProgressStyle(
          color: AppColors.goldPrimary,
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.goldGlowSoft,
        );
      case AppProgressBarType.spiritual:
        return _CircularProgressStyle(
          color: const Color(0xFFa78bfa),
          backgroundColor: AppColors.primaryLight,
          glow: AppShadows.spiritualGlow,
        );
    }
  }
}

class _CircularProgressStyle {
  final Color color;
  final Color backgroundColor;
  final List<BoxShadow> glow;

  _CircularProgressStyle({
    required this.color,
    required this.backgroundColor,
    required this.glow,
  });
}
