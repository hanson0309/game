import 'package:flutter/material.dart';
import 'app_colors.dart';

/// 修仙游戏 UI 2.0 - 新国风极简主义阴影系统
/// 设计理念：轻盈的阴影 + 灵气发光效果
class AppShadows {
  // ==================== 标准阴影层级 ====================

  /// 无阴影
  static const List<BoxShadow> none = [];

  /// 小阴影 - 轻微浮起
  static const List<BoxShadow> small = [
    BoxShadow(
      color: Color(0x1a000000),
      blurRadius: 4,
      offset: Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  /// 中等阴影 - 明显浮起
  static const List<BoxShadow> medium = [
    BoxShadow(
      color: Color(0x26000000),
      blurRadius: 8,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x0d000000),
      blurRadius: 4,
      offset: Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  /// 大阴影 - 强烈浮起
  static const List<BoxShadow> large = [
    BoxShadow(
      color: Color(0x33000000),
      blurRadius: 16,
      offset: Offset(0, 8),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x1a000000),
      blurRadius: 8,
      offset: Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  /// 超大阴影 - 极强浮起
  static const List<BoxShadow> xlarge = [
    BoxShadow(
      color: Color(0x40000000),
      blurRadius: 24,
      offset: Offset(0, 12),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x26000000),
      blurRadius: 12,
      offset: Offset(0, 6),
      spreadRadius: 0,
    ),
  ];

  // ==================== 发光效果 ====================

  /// 金色发光 - 流金效果
  static const List<BoxShadow> goldGlow = [
    BoxShadow(
      color: Color(0x80d4af37),
      blurRadius: 12,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x40d4af37),
      blurRadius: 24,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 淡金色发光 - 柔和流金
  static const List<BoxShadow> goldGlowSoft = [
    BoxShadow(
      color: Color(0x60d4af37),
      blurRadius: 8,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x30d4af37),
      blurRadius: 16,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 强金色发光 - 强烈流金
  static const List<BoxShadow> goldGlowStrong = [
    BoxShadow(
      color: Color(0xa0d4af37),
      blurRadius: 16,
      offset: Offset(0, 0),
      spreadRadius: 2,
    ),
    BoxShadow(
      color: Color(0x60d4af37),
      blurRadius: 32,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 灵气发光 - 紫色灵力
  static const List<BoxShadow> spiritualGlow = [
    BoxShadow(
      color: Color(0x80a78bfa),
      blurRadius: 12,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x40a78bfa),
      blurRadius: 24,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 翡翠发光 - 生命之光
  static const List<BoxShadow> jadeGlow = [
    BoxShadow(
      color: Color(0x8000a86b),
      blurRadius: 12,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x4000a86b),
      blurRadius: 24,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 灵蓝发光 - 法力之光
  static const List<BoxShadow> spiritBlueGlow = [
    BoxShadow(
      color: Color(0x804fc3f7),
      blurRadius: 12,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x404fc3f7),
      blurRadius: 24,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 赤焰发光 - 战斗之光
  static const List<BoxShadow> flameGlow = [
    BoxShadow(
      color: Color(0x80e74c3c),
      blurRadius: 12,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: Color(0x40e74c3c),
      blurRadius: 24,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  // ==================== 境界专属发光 ====================

  /// 凡人 - 无光
  static const List<BoxShadow> realmMortalGlow = none;

  /// 练气 - 蓝光
  static const List<BoxShadow> realmQiGlow = [
    BoxShadow(
      color: Color(0x803498db),
      blurRadius: 10,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 金丹 - 金光
  static const List<BoxShadow> realmGoldenGlow = [
    BoxShadow(
      color: Color(0x80f1c40f),
      blurRadius: 12,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 元婴 - 紫光
  static const List<BoxShadow> realmNascentGlow = [
    BoxShadow(
      color: Color(0x809b59b6),
      blurRadius: 14,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 化神 - 橙光
  static const List<BoxShadow> realmSpiritGlow = [
    BoxShadow(
      color: Color(0x80e67e22),
      blurRadius: 16,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 真仙 - 青光
  static const List<BoxShadow> realmImmortalGlow = [
    BoxShadow(
      color: Color(0x8000cec9),
      blurRadius: 18,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 神君 - 红光
  static const List<BoxShadow> realmDivineGlow = [
    BoxShadow(
      color: Color(0x80ff6b6b),
      blurRadius: 20,
      offset: Offset(0, 0),
      spreadRadius: 2,
    ),
  ];

  // ==================== 稀有度发光 ====================

  /// 普通 - 无光
  static const List<BoxShadow> rarityCommonGlow = none;

  /// 优秀 - 绿光
  static const List<BoxShadow> rarityUncommonGlow = [
    BoxShadow(
      color: Color(0x604ade80),
      blurRadius: 8,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 稀有 - 蓝光
  static const List<BoxShadow> rarityRareGlow = [
    BoxShadow(
      color: Color(0x703b82f6),
      blurRadius: 10,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 史诗 - 紫光
  static const List<BoxShadow> rarityEpicGlow = [
    BoxShadow(
      color: Color(0x80a855f7),
      blurRadius: 12,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 传说 - 橙光
  static const List<BoxShadow> rarityLegendaryGlow = [
    BoxShadow(
      color: Color(0x90f59e0b),
      blurRadius: 14,
      offset: Offset(0, 0),
      spreadRadius: 0,
    ),
  ];

  /// 神话 - 红光
  static const List<BoxShadow> rarityMythicGlow = [
    BoxShadow(
      color: Color(0xa0ef4444),
      blurRadius: 16,
      offset: Offset(0, 0),
      spreadRadius: 2,
    ),
  ];

  // ==================== 常用组件阴影 ====================

  /// 卡片阴影
  static const List<BoxShadow> card = medium;

  /// 卡片悬停阴影
  static const List<BoxShadow> cardHover = large;

  /// 按钮阴影
  static const List<BoxShadow> button = small;

  /// 按钮按下阴影
  static const List<BoxShadow> buttonPressed = none;

  /// 对话框阴影
  static const List<BoxShadow> dialog = xlarge;

  /// 底部弹窗阴影
  static const List<BoxShadow> bottomSheet = large;

  /// 浮动操作按钮阴影
  static const List<BoxShadow> fab = medium;

  /// 导航栏阴影
  static const List<BoxShadow> navbar = small;

  /// 工具提示阴影
  static const List<BoxShadow> tooltip = small;

  // ==================== 辅助方法 ====================

  /// 根据境界等级获取发光效果
  static List<BoxShadow> getRealmGlow(int realmLevel) {
    if (realmLevel <= 0) return realmMortalGlow;
    if (realmLevel <= 1) return realmQiGlow;
    if (realmLevel <= 3) return realmGoldenGlow;
    if (realmLevel <= 4) return realmNascentGlow;
    if (realmLevel <= 5) return realmSpiritGlow;
    if (realmLevel <= 15) return realmImmortalGlow;
    return realmDivineGlow;
  }

  /// 根据稀有度获取发光效果
  static List<BoxShadow> getRarityGlow(String rarity) {
    switch (rarity.toLowerCase()) {
      case 'common':
      case '普通':
        return rarityCommonGlow;
      case 'uncommon':
      case '优秀':
      case '不凡':
        return rarityUncommonGlow;
      case 'rare':
      case '稀有':
        return rarityRareGlow;
      case 'epic':
      case '史诗':
        return rarityEpicGlow;
      case 'legendary':
      case '传说':
        return rarityLegendaryGlow;
      case 'mythic':
      case '神话':
        return rarityMythicGlow;
      default:
        return rarityCommonGlow;
    }
  }

  /// 创建自定义发光效果
  static List<BoxShadow> customGlow({
    required Color color,
    double blurRadius = 12,
    double spreadRadius = 0,
    double opacity = 0.5,
  }) {
    return [
      BoxShadow(
        color: color.withOpacity(opacity),
        blurRadius: blurRadius,
        offset: Offset.zero,
        spreadRadius: spreadRadius,
      ),
      BoxShadow(
        color: color.withOpacity(opacity * 0.5),
        blurRadius: blurRadius * 2,
        offset: Offset.zero,
        spreadRadius: 0,
      ),
    ];
  }

  /// 创建自定义阴影
  static List<BoxShadow> customShadow({
    Color color = const Color(0x26000000),
    double blurRadius = 8,
    Offset offset = const Offset(0, 4),
    double spreadRadius = 0,
  }) {
    return [
      BoxShadow(
        color: color,
        blurRadius: blurRadius,
        offset: offset,
        spreadRadius: spreadRadius,
      ),
    ];
  }

  /// 组合阴影和发光效果
  static List<BoxShadow> combine(
    List<BoxShadow> shadow,
    List<BoxShadow> glow,
  ) {
    return [...shadow, ...glow];
  }
}
