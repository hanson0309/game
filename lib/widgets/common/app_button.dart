import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

/// 通用按钮组件 - 支持多种样式和状态
class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final AppButtonSize size;
  final bool isLoading;
  final bool isDisabled;
  final IconData? icon;
  final bool iconRight;
  final double? width;
  final Color? customColor;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.size = AppButtonSize.medium,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.iconRight = false,
    this.width,
    this.customColor,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.buttonPress,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: AppDurations.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (!_isDisabled) {
      setState(() => _isPressed = true);
      _controller.forward();
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (!_isDisabled) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  void _handleTapCancel() {
    if (!_isDisabled) {
      setState(() => _isPressed = false);
      _controller.reverse();
    }
  }

  bool get _isDisabled => widget.isDisabled || widget.isLoading || widget.onPressed == null;

  @override
  Widget build(BuildContext context) {
    final buttonStyle = _getButtonStyle();

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      onTap: _isDisabled ? null : widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.width,
          padding: buttonStyle.padding,
          decoration: BoxDecoration(
            color: buttonStyle.backgroundColor,
            borderRadius: buttonStyle.borderRadius,
            border: buttonStyle.border,
            boxShadow: _isPressed ? AppShadows.buttonPressed : buttonStyle.boxShadow,
            gradient: buttonStyle.gradient,
          ),
          child: widget.isLoading
              ? _buildLoadingIndicator(buttonStyle)
              : _buildContent(buttonStyle),
        ),
      ),
    );
  }

  Widget _buildContent(_ButtonStyle style) {
    final textWidget = Text(
      widget.text,
      style: style.textStyle,
      textAlign: TextAlign.center,
    );

    if (widget.icon == null) {
      return Center(child: textWidget);
    }

    final iconWidget = Icon(
      widget.icon,
      color: style.textStyle.color,
      size: style.iconSize,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: widget.iconRight
          ? [textWidget, AppSpacing.hGapSm, iconWidget]
          : [iconWidget, AppSpacing.hGapSm, textWidget],
    );
  }

  Widget _buildLoadingIndicator(_ButtonStyle style) {
    return Center(
      child: SizedBox(
        width: style.iconSize,
        height: style.iconSize,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            style.textStyle.color ?? AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  _ButtonStyle _getButtonStyle() {
    switch (widget.type) {
      case AppButtonType.primary:
        return _getPrimaryStyle();
      case AppButtonType.secondary:
        return _getSecondaryStyle();
      case AppButtonType.ghost:
        return _getGhostStyle();
      case AppButtonType.danger:
        return _getDangerStyle();
      case AppButtonType.success:
        return _getSuccessStyle();
    }
  }

  _ButtonStyle _getPrimaryStyle() {
    final baseColor = widget.customColor ?? AppColors.goldPrimary;
    return _ButtonStyle(
      backgroundColor: _isDisabled ? AppColors.inkGray : baseColor,
      textStyle: _getTextStyle().copyWith(
        color: _isDisabled ? AppColors.textDisabled : AppColors.primaryDark,
      ),
      borderRadius: AppRadius.button,
      boxShadow: _isDisabled ? AppShadows.none : AppShadows.goldGlowSoft,
      padding: _getPadding(),
      iconSize: _getIconSize(),
    );
  }

  _ButtonStyle _getSecondaryStyle() {
    return _ButtonStyle(
      backgroundColor: _isDisabled ? AppColors.inkGray : AppColors.primaryLight,
      textStyle: _getTextStyle().copyWith(
        color: _isDisabled ? AppColors.textDisabled : AppColors.textPrimary,
      ),
      borderRadius: AppRadius.button,
      boxShadow: _isDisabled ? AppShadows.none : AppShadows.small,
      padding: _getPadding(),
      iconSize: _getIconSize(),
    );
  }

  _ButtonStyle _getGhostStyle() {
    final baseColor = widget.customColor ?? AppColors.goldPrimary;
    return _ButtonStyle(
      backgroundColor: Colors.transparent,
      textStyle: _getTextStyle().copyWith(
        color: _isDisabled ? AppColors.textDisabled : baseColor,
      ),
      borderRadius: AppRadius.button,
      border: Border.all(
        color: _isDisabled ? AppColors.textDisabled : baseColor,
        width: 1.5,
      ),
      boxShadow: AppShadows.none,
      padding: _getPadding(),
      iconSize: _getIconSize(),
    );
  }

  _ButtonStyle _getDangerStyle() {
    return _ButtonStyle(
      backgroundColor: _isDisabled ? AppColors.inkGray : AppColors.danger,
      textStyle: _getTextStyle().copyWith(
        color: _isDisabled ? AppColors.textDisabled : AppColors.textPrimary,
      ),
      borderRadius: AppRadius.button,
      boxShadow: _isDisabled ? AppShadows.none : AppShadows.flameGlow,
      padding: _getPadding(),
      iconSize: _getIconSize(),
    );
  }

  _ButtonStyle _getSuccessStyle() {
    return _ButtonStyle(
      backgroundColor: _isDisabled ? AppColors.inkGray : AppColors.success,
      textStyle: _getTextStyle().copyWith(
        color: _isDisabled ? AppColors.textDisabled : AppColors.primaryDark,
      ),
      borderRadius: AppRadius.button,
      boxShadow: _isDisabled ? AppShadows.none : AppShadows.jadeGlow,
      padding: _getPadding(),
      iconSize: _getIconSize(),
    );
  }

  TextStyle _getTextStyle() {
    switch (widget.size) {
      case AppButtonSize.small:
        return AppTextStyles.buttonSmall;
      case AppButtonSize.medium:
        return AppTextStyles.button;
      case AppButtonSize.large:
        return AppTextStyles.buttonLarge;
    }
  }

  EdgeInsets _getPadding() {
    switch (widget.size) {
      case AppButtonSize.small:
        return AppSpacing.buttonPaddingSmall;
      case AppButtonSize.medium:
        return AppSpacing.buttonPadding;
      case AppButtonSize.large:
        return AppSpacing.buttonPaddingLarge;
    }
  }

  double _getIconSize() {
    switch (widget.size) {
      case AppButtonSize.small:
        return 16;
      case AppButtonSize.medium:
        return 20;
      case AppButtonSize.large:
        return 24;
    }
  }
}

class _ButtonStyle {
  final Color backgroundColor;
  final TextStyle textStyle;
  final BorderRadius borderRadius;
  final Border? border;
  final List<BoxShadow> boxShadow;
  final EdgeInsets padding;
  final double iconSize;
  final Gradient? gradient;

  _ButtonStyle({
    required this.backgroundColor,
    required this.textStyle,
    required this.borderRadius,
    this.border,
    required this.boxShadow,
    required this.padding,
    required this.iconSize,
    this.gradient,
  });
}

enum AppButtonType {
  primary,
  secondary,
  ghost,
  danger,
  success,
}

enum AppButtonSize {
  small,
  medium,
  large,
}

/// 图标按钮组件
class AppIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? backgroundColor;
  final double size;
  final bool showGlow;

  const AppIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.color,
    this.backgroundColor,
    this.size = 40,
    this.showGlow = false,
  });

  @override
  State<AppIconButton> createState() => _AppIconButtonState();
}

class _AppIconButtonState extends State<AppIconButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppDurations.buttonPress,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: AppDurations.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = widget.color ?? AppColors.goldPrimary;
    final bgColor = widget.backgroundColor ?? AppColors.primaryLight;

    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onPressed,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(widget.size / 4),
            boxShadow: widget.showGlow ? AppShadows.goldGlowSoft : AppShadows.small,
          ),
          child: Icon(
            widget.icon,
            color: iconColor,
            size: widget.size * 0.5,
          ),
        ),
      ),
    );
  }
}
