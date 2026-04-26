import 'package:flutter/material.dart';

/// 修仙游戏 UI 2.0 - 新国风极简主义间距系统
/// 设计理念：基于 4dp 的间距系统，保持视觉节奏
class AppSpacing {
  // ==================== 基础间距常量 ====================

  /// 极小间距 - 4dp
  static const double xs = 4.0;

  /// 小间距 - 8dp
  static const double sm = 8.0;

  /// 中等间距 - 16dp
  static const double md = 16.0;

  /// 大间距 - 24dp
  static const double lg = 24.0;

  /// 超大间距 - 32dp
  static const double xl = 32.0;

  /// 极大间距 - 48dp
  static const double xxl = 48.0;

  // ==================== EdgeInsets 预定义 ====================

  /// 零间距
  static const EdgeInsets zero = EdgeInsets.zero;

  /// 极小内边距 - 4dp
  static const EdgeInsets paddingXs = EdgeInsets.all(xs);

  /// 小内边距 - 8dp
  static const EdgeInsets paddingSm = EdgeInsets.all(sm);

  /// 中等内边距 - 16dp
  static const EdgeInsets paddingMd = EdgeInsets.all(md);

  /// 大内边距 - 24dp
  static const EdgeInsets paddingLg = EdgeInsets.all(lg);

  /// 超大内边距 - 32dp
  static const EdgeInsets paddingXl = EdgeInsets.all(xl);

  /// 极大内边距 - 48dp
  static const EdgeInsets paddingXxl = EdgeInsets.all(xxl);

  // ==================== 水平间距 ====================

  /// 极小水平内边距
  static const EdgeInsets horizontalXs = EdgeInsets.symmetric(horizontal: xs);

  /// 小水平内边距
  static const EdgeInsets horizontalSm = EdgeInsets.symmetric(horizontal: sm);

  /// 中等水平内边距
  static const EdgeInsets horizontalMd = EdgeInsets.symmetric(horizontal: md);

  /// 大水平内边距
  static const EdgeInsets horizontalLg = EdgeInsets.symmetric(horizontal: lg);

  /// 超大水平内边距
  static const EdgeInsets horizontalXl = EdgeInsets.symmetric(horizontal: xl);

  /// 极大水平内边距
  static const EdgeInsets horizontalXxl = EdgeInsets.symmetric(horizontal: xxl);

  // ==================== 垂直间距 ====================

  /// 极小垂直内边距
  static const EdgeInsets verticalXs = EdgeInsets.symmetric(vertical: xs);

  /// 小垂直内边距
  static const EdgeInsets verticalSm = EdgeInsets.symmetric(vertical: sm);

  /// 中等垂直内边距
  static const EdgeInsets verticalMd = EdgeInsets.symmetric(vertical: md);

  /// 大垂直内边距
  static const EdgeInsets verticalLg = EdgeInsets.symmetric(vertical: lg);

  /// 超大垂直内边距
  static const EdgeInsets verticalXl = EdgeInsets.symmetric(vertical: xl);

  /// 极大垂直内边距
  static const EdgeInsets verticalXxl = EdgeInsets.symmetric(vertical: xxl);

  // ==================== 常用组合间距 ====================

  /// 卡片内边距 - 16dp
  static const EdgeInsets cardPadding = EdgeInsets.all(md);

  /// 卡片小内边距 - 12dp
  static const EdgeInsets cardPaddingSmall = EdgeInsets.all(12.0);

  /// 卡片大内边距 - 20dp
  static const EdgeInsets cardPaddingLarge = EdgeInsets.all(20.0);

  /// 页面内边距 - 水平 16dp，垂直 24dp
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: lg,
  );

  /// 页面水平内边距 - 16dp
  static const EdgeInsets pageHorizontal = EdgeInsets.symmetric(horizontal: md);

  /// 页面垂直内边距 - 24dp
  static const EdgeInsets pageVertical = EdgeInsets.symmetric(vertical: lg);

  /// 列表项内边距 - 水平 16dp，垂直 12dp
  static const EdgeInsets listItemPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: 12.0,
  );

  /// 按钮内边距 - 水平 24dp，垂直 12dp
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: 12.0,
  );

  /// 小按钮内边距 - 水平 16dp，垂直 8dp
  static const EdgeInsets buttonPaddingSmall = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );

  /// 大按钮内边距 - 水平 32dp，垂直 16dp
  static const EdgeInsets buttonPaddingLarge = EdgeInsets.symmetric(
    horizontal: xl,
    vertical: md,
  );

  /// 对话框内边距 - 24dp
  static const EdgeInsets dialogPadding = EdgeInsets.all(lg);

  /// 对话框内容内边距 - 水平 24dp，垂直 16dp
  static const EdgeInsets dialogContentPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: md,
  );

  /// 输入框内边距 - 水平 16dp，垂直 12dp
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: 12.0,
  );

  /// 标签内边距 - 水平 8dp，垂直 4dp
  static const EdgeInsets labelPadding = EdgeInsets.symmetric(
    horizontal: sm,
    vertical: xs,
  );

  /// 徽章内边距 - 水平 12dp，垂直 6dp
  static const EdgeInsets badgePadding = EdgeInsets.symmetric(
    horizontal: 12.0,
    vertical: 6.0,
  );

  // ==================== SizedBox 间隔 ====================

  /// 极小垂直间隔 - 4dp
  static const Widget gapXs = SizedBox(height: xs);

  /// 小垂直间隔 - 8dp
  static const Widget gapSm = SizedBox(height: sm);

  /// 中等垂直间隔 - 16dp
  static const Widget gapMd = SizedBox(height: md);

  /// 大垂直间隔 - 24dp
  static const Widget gapLg = SizedBox(height: lg);

  /// 超大垂直间隔 - 32dp
  static const Widget gapXl = SizedBox(height: xl);

  /// 极大垂直间隔 - 48dp
  static const Widget gapXxl = SizedBox(height: xxl);

  /// 极小水平间隔 - 4dp
  static const Widget hGapXs = SizedBox(width: xs);

  /// 小水平间隔 - 8dp
  static const Widget hGapSm = SizedBox(width: sm);

  /// 中等水平间隔 - 16dp
  static const Widget hGapMd = SizedBox(width: md);

  /// 大水平间隔 - 24dp
  static const Widget hGapLg = SizedBox(width: lg);

  /// 超大水平间隔 - 32dp
  static const Widget hGapXl = SizedBox(width: xl);

  /// 极大水平间隔 - 48dp
  static const Widget hGapXxl = SizedBox(width: xxl);

  // ==================== 辅助方法 ====================

  /// 创建自定义垂直间隔
  static Widget gap(double height) => SizedBox(height: height);

  /// 创建自定义水平间隔
  static Widget hGap(double width) => SizedBox(width: width);

  /// 创建自定义内边距
  static EdgeInsets padding(double value) => EdgeInsets.all(value);

  /// 创建自定义水平内边距
  static EdgeInsets horizontal(double value) =>
      EdgeInsets.symmetric(horizontal: value);

  /// 创建自定义垂直内边距
  static EdgeInsets vertical(double value) =>
      EdgeInsets.symmetric(vertical: value);

  /// 创建自定义对称内边距
  static EdgeInsets symmetric({double horizontal = 0, double vertical = 0}) =>
      EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical);

  /// 创建自定义 LTRB 内边距
  static EdgeInsets only({
    double left = 0,
    double top = 0,
    double right = 0,
    double bottom = 0,
  }) =>
      EdgeInsets.only(left: left, top: top, right: right, bottom: bottom);
}
