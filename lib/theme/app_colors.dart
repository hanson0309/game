import 'package:flutter/material.dart';

/// 修仙游戏 UI 3.0 - 水墨写意设计系统
/// 设计理念：水墨雅致 + 灵气流动
class AppColors {
  // ==================== 主色调 - 水墨雅致 ====================

  /// 浓墨 - 主背景
  static const Color inkDark = Color(0xFF1A1D2E);

  /// 中墨 - 次级背景
  static const Color inkMid = Color(0xFF2D3142);

  /// 淡墨 - 辅助背景
  static const Color inkLight = Color(0xFF4A4A4A);

  /// 宣纸白
  static const Color paperWhite = Color(0xFFF5F5F0);

  /// 烟灰
  static const Color smokeGray = Color(0xFF8A8A8A);

  // ==================== 点缀色 - 灵气流动 ====================

  /// 古典金
  static const Color goldPrimary = Color(0xFFD4AF37);

  /// 淡金
  static const Color goldLight = Color(0xFFF4E4BA);

  /// 淡雅青
  static const Color cyanElegant = Color(0xFF7FCDCD);

  /// 灵紫
  static const Color spiritPurple = Color(0xFF9B59B6);

  /// 翡翠绿
  static const Color jadeGreen = Color(0xFF00A86B);

  /// 赤焰红
  static const Color flameRed = Color(0xFFE74C3C);

  // ==================== 境界专属色（水墨风格）====================

  /// 凡人 - 烟灰
  static const Color realmMortal = Color(0xFF95A5A6);

  /// 练气 - 淡青
  static const Color realmQi = Color(0xFF7FCDCD);

  /// 金丹 - 古金
  static const Color realmGolden = Color(0xFFD4AF37);

  /// 元婴 - 灵紫
  static const Color realmNascent = Color(0xFF9B59B6);

  /// 化神 - 朱砂
  static const Color realmSpirit = Color(0xFFE67E22);

  /// 真仙 - 碧玉
  static const Color realmImmortal = Color(0xFF00CEC9);

  /// 神君 - 赤金
  static const Color realmDivine = Color(0xFFFF6B6B);

  // ==================== 稀有度颜色系统 ====================

  /// 普通 - 烟灰
  static const Color rarityCommon = Color(0xFF9CA3AF);

  /// 优秀 - 翠绿
  static const Color rarityUncommon = Color(0xFF4ADE80);

  /// 稀有 - 淡青
  static const Color rarityRare = Color(0xFF7FCDCD);

  /// 史诗 - 灵紫
  static const Color rarityEpic = Color(0xFF9B59B6);

  /// 传说 - 古金
  static const Color rarityLegendary = Color(0xFFD4AF37);

  /// 神话 - 赤金
  static const Color rarityMythic = Color(0xFFEF4444);

  // ==================== 功能色 ====================

  /// 成功
  static const Color success = Color(0xFF4ADE80);

  /// 警告
  static const Color warning = Color(0xFFFBBF24);

  /// 危险
  static const Color danger = Color(0xFFEF4444);

  /// 信息
  static const Color info = Color(0xFF7FCDCD);

  // ==================== 文字色 ====================

  /// 主要文字 - 宣纸白
  static const Color textPrimary = Color(0xFFF5F5F0);

  /// 次要文字 - 烟灰
  static const Color textSecondary = Color(0xFFB0B0B0);

  /// 辅助文字 - 淡墨
  static const Color textTertiary = Color(0xFF808080);

  /// 禁用文字
  static const Color textDisabled = Color(0xFF505050);

  // ==================== 边框色 ====================

  /// 默认边框 - 淡墨
  static const Color border = Color(0xFF3A3A4E);

  /// 浅色边框
  static const Color borderLight = Color(0xFF4A4A5E);

  // ==================== 叠加色 ====================

  /// 遮罩
  static const Color overlay = Color(0x80000000);

  /// 浅遮罩
  static const Color overlayLight = Color(0x40000000);

  // ==================== 渐变色 - 灵气流动 ====================

  /// 金青渐变 - 主要强调
  static const LinearGradient gradientGoldCyan = LinearGradient(
    colors: [Color(0xFFD4AF37), Color(0xFF7FCDCD)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 紫金渐变 - 高级强调
  static const LinearGradient gradientPurpleGold = LinearGradient(
    colors: [Color(0xFF9B59B6), Color(0xFFD4AF37)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 生命值渐变（翡翠）
  static const LinearGradient gradientHealth = LinearGradient(
    colors: [Color(0xFF00A86B), Color(0xFF4ADE80)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// 法力值渐变（淡青）
  static const LinearGradient gradientMana = LinearGradient(
    colors: [Color(0xFF5FB3B3), Color(0xFF7FCDCD)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// 经验值渐变（流金）
  static const LinearGradient gradientExp = LinearGradient(
    colors: [Color(0xFFD4AF37), Color(0xFFF4E4BA)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// 灵力渐变（紫金）
  static const LinearGradient gradientSpiritual = LinearGradient(
    colors: [Color(0xFF9B59B6), Color(0xFFD4AF37)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ==================== 水墨背景渐变 ====================

  /// 水墨背景渐变
  static const LinearGradient gradientInkBackground = LinearGradient(
    colors: [Color(0xFF1A1D2E), Color(0xFF2D3142), Color(0xFF1A1D2E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.5, 1.0],
  );

  // ==================== 辅助方法 ====================

  /// 根据境界等级获取颜色
  static Color getRealmColor(int realmLevel) {
    if (realmLevel <= 0) return realmMortal;
    if (realmLevel <= 1) return realmQi;
    if (realmLevel <= 3) return realmGolden;
    if (realmLevel <= 4) return realmNascent;
    if (realmLevel <= 5) return realmSpirit;
    if (realmLevel <= 15) return realmImmortal;
    return realmDivine;
  }

  /// 根据稀有度获取颜色
  static Color getRarityColor(String rarity) {
    switch (rarity.toLowerCase()) {
      case 'common':
      case '普通':
        return rarityCommon;
      case 'uncommon':
      case '优秀':
      case '不凡':
        return rarityUncommon;
      case 'rare':
      case '稀有':
        return rarityRare;
      case 'epic':
      case '史诗':
        return rarityEpic;
      case 'legendary':
      case '传说':
        return rarityLegendary;
      case 'mythic':
      case '神话':
        return rarityMythic;
      default:
        return rarityCommon;
    }
  }

  // ==================== 旧版兼容（逐步废弃）====================

  @Deprecated('Use inkDark instead')
  static const Color primaryDark = inkDark;

  @Deprecated('Use inkMid instead')
  static const Color primaryMid = inkMid;

  @Deprecated('Use inkLight instead')
  static const Color primaryLight = inkLight;

  @Deprecated('Use cyanElegant instead')
  static const Color spiritBlue = cyanElegant;
}
