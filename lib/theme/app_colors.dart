import 'package:flutter/material.dart';

/// 修仙游戏 UI 2.0 - 新国风极简主义色彩系统
/// 设计理念：墨韵青黛 + 流金点缀
class AppColors {
  // ==================== 主色调 - 墨韵青黛 ====================

  /// 深夜蓝黑 - 主背景
  static const Color primaryDark = Color(0xFF1a1a2e);

  /// 深海靛蓝 - 次级背景
  static const Color primaryMid = Color(0xFF16213e);

  /// 靛青 - 强调背景
  static const Color primaryLight = Color(0xFF0f3460);

  // ==================== 辅助色 - 水墨意境 ====================

  /// 浓墨
  static const Color inkBlack = Color(0xFF2c2c2c);

  /// 淡墨
  static const Color inkGray = Color(0xFF5a5a5a);

  /// 宣纸白
  static const Color paperWhite = Color(0xFFf5f0e8);

  /// 古卷黄
  static const Color parchment = Color(0xFFe8e0d0);

  // ==================== 点缀色 - 流金仙气 ====================

  /// 仙金 - 主要点缀色
  static const Color goldPrimary = Color(0xFFd4af37);

  /// 淡金
  static const Color goldLight = Color(0xFFf4e4ba);

  /// 翡翠 - 生命
  static const Color jadeGreen = Color(0xFF00a86b);

  /// 灵蓝 - 法力
  static const Color spiritBlue = Color(0xFF4fc3f7);

  /// 赤焰 - 警告/战斗
  static const Color flameRed = Color(0xFFe74c3c);

  // ==================== 境界专属色 ====================

  /// 凡人 - 灰
  static const Color realmMortal = Color(0xFF95a5a6);

  /// 练气 - 蓝
  static const Color realmQi = Color(0xFF3498db);

  /// 金丹 - 金
  static const Color realmGolden = Color(0xFFf1c40f);

  /// 元婴 - 紫
  static const Color realmNascent = Color(0xFF9b59b6);

  /// 化神 - 橙
  static const Color realmSpirit = Color(0xFFe67e22);

  /// 真仙 - 青
  static const Color realmImmortal = Color(0xFF00cec9);

  /// 神君 - 红
  static const Color realmDivine = Color(0xFFff6b6b);

  // ==================== 稀有度颜色系统 ====================

  /// 普通 - 灰
  static const Color rarityCommon = Color(0xFF9ca3af);

  /// 优秀 - 绿
  static const Color rarityUncommon = Color(0xFF4ade80);

  /// 稀有 - 蓝
  static const Color rarityRare = Color(0xFF3b82f6);

  /// 史诗 - 紫
  static const Color rarityEpic = Color(0xFFa855f7);

  /// 传说 - 橙
  static const Color rarityLegendary = Color(0xFFf59e0b);

  /// 神话 - 红
  static const Color rarityMythic = Color(0xFFef4444);

  // ==================== 功能色 ====================

  /// 成功
  static const Color success = Color(0xFF4ade80);

  /// 警告
  static const Color warning = Color(0xFFfbbf24);

  /// 危险
  static const Color danger = Color(0xFFef4444);

  /// 信息
  static const Color info = Color(0xFF22d3ee);

  // ==================== 文字色 ====================

  /// 主要文字
  static const Color textPrimary = Color(0xFFffffff);

  /// 次要文字
  static const Color textSecondary = Color(0xFFb0b0b0);

  /// 辅助文字
  static const Color textTertiary = Color(0xFF808080);

  /// 禁用文字
  static const Color textDisabled = Color(0xFF505050);

  // ==================== 边框色 ====================

  /// 默认边框
  static const Color border = Color(0xFF2a2a3e);

  /// 浅色边框
  static const Color borderLight = Color(0xFF3a3a4e);

  // ==================== 叠加色 ====================

  /// 遮罩
  static const Color overlay = Color(0x80000000);

  /// 浅遮罩
  static const Color overlayLight = Color(0x40000000);

  // ==================== 渐变色 ====================

  /// 主色渐变
  static const LinearGradient gradientPrimary = LinearGradient(
    colors: [Color(0xFFd4af37), Color(0xFFf4e4ba)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// 生命值渐变（翡翠）
  static const LinearGradient gradientHealth = LinearGradient(
    colors: [Color(0xFF00a86b), Color(0xFF00d68f)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// 法力值渐变（灵蓝）
  static const LinearGradient gradientMana = LinearGradient(
    colors: [Color(0xFF0288d1), Color(0xFF4fc3f7)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// 经验值渐变（流金）
  static const LinearGradient gradientExp = LinearGradient(
    colors: [Color(0xFFfbbf24), Color(0xFFf59e0b)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  /// 灵力渐变（紫色）
  static const LinearGradient gradientSpiritual = LinearGradient(
    colors: [Color(0xFFa78bfa), Color(0xFF8b5cf6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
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
}
