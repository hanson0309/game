import 'package:flutter/material.dart';

/// 修仙游戏 UI 2.0 - 新国风极简主义圆角系统
/// 设计理念：柔和的圆角，营造温润如玉的质感
class AppRadius {
  // ==================== 基础圆角常量 ====================

  /// 极小圆角 - 4dp
  static const double xs = 4.0;

  /// 小圆角 - 8dp
  static const double sm = 8.0;

  /// 中等圆角 - 12dp
  static const double md = 12.0;

  /// 大圆角 - 16dp
  static const double lg = 16.0;

  /// 超大圆角 - 24dp
  static const double xl = 24.0;

  /// 完全圆形 - 9999dp
  static const double full = 9999.0;

  // ==================== BorderRadius 预定义 ====================

  /// 零圆角
  static const BorderRadius zero = BorderRadius.zero;

  /// 极小圆角 - 4dp
  static const BorderRadius radiusXs = BorderRadius.all(Radius.circular(xs));

  /// 小圆角 - 8dp
  static const BorderRadius radiusSm = BorderRadius.all(Radius.circular(sm));

  /// 中等圆角 - 12dp
  static const BorderRadius radiusMd = BorderRadius.all(Radius.circular(md));

  /// 大圆角 - 16dp
  static const BorderRadius radiusLg = BorderRadius.all(Radius.circular(lg));

  /// 超大圆角 - 24dp
  static const BorderRadius radiusXl = BorderRadius.all(Radius.circular(xl));

  /// 完全圆形
  static const BorderRadius radiusFull = BorderRadius.all(Radius.circular(full));

  // ==================== 顶部圆角 ====================

  /// 极小顶部圆角
  static const BorderRadius topXs = BorderRadius.only(
    topLeft: Radius.circular(xs),
    topRight: Radius.circular(xs),
  );

  /// 小顶部圆角
  static const BorderRadius topSm = BorderRadius.only(
    topLeft: Radius.circular(sm),
    topRight: Radius.circular(sm),
  );

  /// 中等顶部圆角
  static const BorderRadius topMd = BorderRadius.only(
    topLeft: Radius.circular(md),
    topRight: Radius.circular(md),
  );

  /// 大顶部圆角
  static const BorderRadius topLg = BorderRadius.only(
    topLeft: Radius.circular(lg),
    topRight: Radius.circular(lg),
  );

  /// 超大顶部圆角
  static const BorderRadius topXl = BorderRadius.only(
    topLeft: Radius.circular(xl),
    topRight: Radius.circular(xl),
  );

  // ==================== 底部圆角 ====================

  /// 极小底部圆角
  static const BorderRadius bottomXs = BorderRadius.only(
    bottomLeft: Radius.circular(xs),
    bottomRight: Radius.circular(xs),
  );

  /// 小底部圆角
  static const BorderRadius bottomSm = BorderRadius.only(
    bottomLeft: Radius.circular(sm),
    bottomRight: Radius.circular(sm),
  );

  /// 中等底部圆角
  static const BorderRadius bottomMd = BorderRadius.only(
    bottomLeft: Radius.circular(md),
    bottomRight: Radius.circular(md),
  );

  /// 大底部圆角
  static const BorderRadius bottomLg = BorderRadius.only(
    bottomLeft: Radius.circular(lg),
    bottomRight: Radius.circular(lg),
  );

  /// 超大底部圆角
  static const BorderRadius bottomXl = BorderRadius.only(
    bottomLeft: Radius.circular(xl),
    bottomRight: Radius.circular(xl),
  );

  // ==================== 左侧圆角 ====================

  /// 极小左侧圆角
  static const BorderRadius leftXs = BorderRadius.only(
    topLeft: Radius.circular(xs),
    bottomLeft: Radius.circular(xs),
  );

  /// 小左侧圆角
  static const BorderRadius leftSm = BorderRadius.only(
    topLeft: Radius.circular(sm),
    bottomLeft: Radius.circular(sm),
  );

  /// 中等左侧圆角
  static const BorderRadius leftMd = BorderRadius.only(
    topLeft: Radius.circular(md),
    bottomLeft: Radius.circular(md),
  );

  /// 大左侧圆角
  static const BorderRadius leftLg = BorderRadius.only(
    topLeft: Radius.circular(lg),
    bottomLeft: Radius.circular(lg),
  );

  /// 超大左侧圆角
  static const BorderRadius leftXl = BorderRadius.only(
    topLeft: Radius.circular(xl),
    bottomLeft: Radius.circular(xl),
  );

  // ==================== 右侧圆角 ====================

  /// 极小右侧圆角
  static const BorderRadius rightXs = BorderRadius.only(
    topRight: Radius.circular(xs),
    bottomRight: Radius.circular(xs),
  );

  /// 小右侧圆角
  static const BorderRadius rightSm = BorderRadius.only(
    topRight: Radius.circular(sm),
    bottomRight: Radius.circular(sm),
  );

  /// 中等右侧圆角
  static const BorderRadius rightMd = BorderRadius.only(
    topRight: Radius.circular(md),
    bottomRight: Radius.circular(md),
  );

  /// 大右侧圆角
  static const BorderRadius rightLg = BorderRadius.only(
    topRight: Radius.circular(lg),
    bottomRight: Radius.circular(lg),
  );

  /// 超大右侧圆角
  static const BorderRadius rightXl = BorderRadius.only(
    topRight: Radius.circular(xl),
    bottomRight: Radius.circular(xl),
  );

  // ==================== 常用组件圆角 ====================

  /// 卡片圆角 - 12dp
  static const BorderRadius card = radiusMd;

  /// 按钮圆角 - 8dp
  static const BorderRadius button = radiusSm;

  /// 输入框圆角 - 8dp
  static const BorderRadius input = radiusSm;

  /// 对话框圆角 - 16dp
  static const BorderRadius dialog = radiusLg;

  /// 底部弹窗圆角 - 顶部 24dp
  static const BorderRadius bottomSheet = topXl;

  /// 标签圆角 - 4dp
  static const BorderRadius label = radiusXs;

  /// 徽章圆角 - 完全圆形
  static const BorderRadius badge = radiusFull;

  /// 头像圆角 - 完全圆形
  static const BorderRadius avatar = radiusFull;

  /// 图片圆角 - 8dp
  static const BorderRadius image = radiusSm;

  /// 面板圆角 - 16dp
  static const BorderRadius panel = radiusLg;

  /// 工具提示圆角 - 8dp
  static const BorderRadius tooltip = radiusSm;

  // ==================== Radius 预定义（用于单个角） ====================

  /// 极小圆角半径
  static const Radius cornerXs = Radius.circular(xs);

  /// 小圆角半径
  static const Radius cornerSm = Radius.circular(sm);

  /// 中等圆角半径
  static const Radius cornerMd = Radius.circular(md);

  /// 大圆角半径
  static const Radius cornerLg = Radius.circular(lg);

  /// 超大圆角半径
  static const Radius cornerXl = Radius.circular(xl);

  /// 完全圆形半径
  static const Radius cornerFull = Radius.circular(full);

  // ==================== 辅助方法 ====================

  /// 创建自定义圆角
  static BorderRadius circular(double radius) =>
      BorderRadius.circular(radius);

  /// 创建自定义顶部圆角
  static BorderRadius top(double radius) => BorderRadius.only(
        topLeft: Radius.circular(radius),
        topRight: Radius.circular(radius),
      );

  /// 创建自定义底部圆角
  static BorderRadius bottom(double radius) => BorderRadius.only(
        bottomLeft: Radius.circular(radius),
        bottomRight: Radius.circular(radius),
      );

  /// 创建自定义左侧圆角
  static BorderRadius left(double radius) => BorderRadius.only(
        topLeft: Radius.circular(radius),
        bottomLeft: Radius.circular(radius),
      );

  /// 创建自定义右侧圆角
  static BorderRadius right(double radius) => BorderRadius.only(
        topRight: Radius.circular(radius),
        bottomRight: Radius.circular(radius),
      );

  /// 创建自定义 LTRB 圆角
  static BorderRadius only({
    double topLeft = 0,
    double topRight = 0,
    double bottomLeft = 0,
    double bottomRight = 0,
  }) =>
      BorderRadius.only(
        topLeft: Radius.circular(topLeft),
        topRight: Radius.circular(topRight),
        bottomLeft: Radius.circular(bottomLeft),
        bottomRight: Radius.circular(bottomRight),
      );
}
