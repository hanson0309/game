import 'package:flutter/material.dart';
import 'app_colors.dart';

/// 修仙游戏 UI 2.0 - 新国风极简主义字体系统
/// 设计理念：现代简约 + 东方韵味
class AppTextStyles {
  // ==================== 标题层级 ====================

  /// H1 - 大标题（界面主标题）
  static const TextStyle h1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  /// H2 - 中标题（区块标题）
  static const TextStyle h2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );

  /// H3 - 小标题（卡片标题）
  static const TextStyle h3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  // ==================== 正文层级 ====================

  /// Body Large - 大正文
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );

  /// Body - 标准正文
  static const TextStyle body = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.1,
    color: AppColors.textPrimary,
  );

  /// Body Small - 小正文
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.5,
    letterSpacing: 0.1,
    color: AppColors.textSecondary,
  );

  /// Caption - 辅助说明文字
  static const TextStyle caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: 0.1,
    color: AppColors.textTertiary,
  );

  /// Small - 极小文字（标签、徽章）
  static const TextStyle small = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 1.3,
    letterSpacing: 0.2,
    color: AppColors.textSecondary,
  );

  // ==================== 特殊样式 ====================

  /// 境界名称 - 大气磅礴
  static const TextStyle realmName = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 2.0,
    color: AppColors.goldPrimary,
    shadows: [
      Shadow(
        color: Color(0x80d4af37),
        blurRadius: 8,
        offset: Offset(0, 2),
      ),
    ],
  );

  /// 境界小标签
  static const TextStyle realmBadge = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  /// 数值显示 - 大数字
  static const TextStyle numberLarge = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.5,
    color: AppColors.goldPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 数值显示 - 中等数字
  static const TextStyle numberMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 数值显示 - 小数字
  static const TextStyle numberSmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.2,
    color: AppColors.textSecondary,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 属性加成 - 绿色正数
  static const TextStyle bonusPositive = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.2,
    color: AppColors.success,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 属性减少 - 红色负数
  static const TextStyle bonusNegative = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.2,
    color: AppColors.danger,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  /// 按钮文字 - 大按钮
  static const TextStyle buttonLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  /// 按钮文字 - 标准按钮
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );

  /// 按钮文字 - 小按钮
  static const TextStyle buttonSmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  /// 标签文字 - 稀有度、状态等
  static const TextStyle label = TextStyle(
    fontSize: 10,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.5,
    color: AppColors.textPrimary,
  );

  /// 描述文字 - 物品描述、技能说明
  static const TextStyle description = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    height: 1.6,
    letterSpacing: 0.1,
    color: AppColors.textSecondary,
  );

  /// 提示文字 - 浮动提示、Toast
  static const TextStyle hint = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 1.4,
    letterSpacing: 0.2,
    color: AppColors.textPrimary,
  );

  /// 对话框标题
  static const TextStyle dialogTitle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: 0.3,
    color: AppColors.textPrimary,
  );

  /// 对话框内容
  static const TextStyle dialogContent = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.6,
    letterSpacing: 0.1,
    color: AppColors.textSecondary,
  );

  /// Tab 标签
  static const TextStyle tab = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.3,
    color: AppColors.textSecondary,
  );

  /// Tab 标签 - 选中状态
  static const TextStyle tabSelected = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.3,
    color: AppColors.goldPrimary,
  );

  // ==================== 辅助方法 ====================

  /// 根据稀有度获取文字样式
  static TextStyle getRarityStyle(String rarity) {
    final color = AppColors.getRarityColor(rarity);
    return TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: 0.3,
      color: color,
    );
  }

  /// 根据境界等级获取文字样式
  static TextStyle getRealmStyle(int realmLevel) {
    final color = AppColors.getRealmColor(realmLevel);
    return TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: 0.5,
      color: color,
      shadows: [
        Shadow(
          color: color.withOpacity(0.5),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  /// 创建带发光效果的文字样式
  static TextStyle withGlow(TextStyle base, Color glowColor, {double blurRadius = 8}) {
    return base.copyWith(
      shadows: [
        Shadow(
          color: glowColor.withOpacity(0.6),
          blurRadius: blurRadius,
          offset: const Offset(0, 0),
        ),
        Shadow(
          color: glowColor.withOpacity(0.3),
          blurRadius: blurRadius * 2,
          offset: const Offset(0, 0),
        ),
      ],
    );
  }

  /// 创建渐变文字样式（需要配合 ShaderMask 使用）
  static TextStyle withGradient(TextStyle base) {
    return base.copyWith(
      foreground: Paint()
        ..shader = AppColors.gradientGoldCyan.createShader(
          const Rect.fromLTWH(0, 0, 200, 70),
        ),
    );
  }
}
