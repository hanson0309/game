import 'package:flutter/material.dart';

/// 修仙游戏 UI 2.0 - 新国风极简主义动画系统
/// 设计理念：流畅自然的动画节奏，营造灵动感
class AppDurations {
  // ==================== 基础时长常量 ====================

  /// 极快 - 100ms（微交互）
  static const Duration instant = Duration(milliseconds: 100);

  /// 快速 - 200ms（按钮反馈）
  static const Duration fast = Duration(milliseconds: 200);

  /// 标准 - 300ms（常规动画）
  static const Duration normal = Duration(milliseconds: 300);

  /// 中等 - 400ms（页面切换）
  static const Duration medium = Duration(milliseconds: 400);

  /// 慢速 - 500ms（复杂动画）
  static const Duration slow = Duration(milliseconds: 500);

  /// 很慢 - 800ms（特殊效果）
  static const Duration verySlow = Duration(milliseconds: 800);

  /// 超慢 - 1200ms（史诗动画）
  static const Duration epic = Duration(milliseconds: 1200);

  // ==================== 具体场景时长 ====================

  /// 按钮点击反馈
  static const Duration buttonPress = fast;

  /// 按钮悬停效果
  static const Duration buttonHover = instant;

  /// 卡片悬停效果
  static const Duration cardHover = fast;

  /// 页面切换动画
  static const Duration pageTransition = medium;

  /// 对话框弹出
  static const Duration dialogShow = normal;

  /// 对话框关闭
  static const Duration dialogHide = fast;

  /// 底部弹窗弹出
  static const Duration bottomSheetShow = medium;

  /// 底部弹窗关闭
  static const Duration bottomSheetHide = normal;

  /// 列表项动画
  static const Duration listItem = fast;

  /// 淡入淡出
  static const Duration fade = normal;

  /// 缩放动画
  static const Duration scale = normal;

  /// 旋转动画
  static const Duration rotate = medium;

  /// 滑动动画
  static const Duration slide = normal;

  /// 展开/收起动画
  static const Duration expand = medium;

  /// 涟漪效果
  static const Duration ripple = normal;

  /// 加载动画
  static const Duration loading = slow;

  /// 进度条动画
  static const Duration progress = normal;

  /// 浮动提示显示
  static const Duration toastShow = fast;

  /// 浮动提示停留
  static const Duration toastStay = Duration(milliseconds: 2000);

  /// 浮动提示隐藏
  static const Duration toastHide = fast;

  // ==================== 修仙特色动画时长 ====================

  /// 灵气汇聚动画
  static const Duration spiritualGather = slow;

  /// 境界突破动画
  static const Duration breakthrough = epic;

  /// 功法施放动画
  static const Duration techniqueRelease = medium;

  /// 装备发光动画
  static const Duration equipmentGlow = slow;

  /// 稀有度闪烁动画
  static const Duration rarityShimmer = verySlow;

  /// 经验值飘出动画
  static const Duration expFloat = slow;

  /// 伤害数字飘出
  static const Duration damageFloat = medium;

  /// 粒子特效
  static const Duration particle = verySlow;

  /// 水墨晕染效果
  static const Duration inkSpread = epic;

  /// 符文旋转动画
  static const Duration runeRotate = Duration(milliseconds: 3000);

  /// 光晕脉动动画
  static const Duration haloPulse = Duration(milliseconds: 2000);

  /// 人物浮动动画
  static const Duration characterFloat = Duration(milliseconds: 3000);

  // ==================== 动画曲线常量 ====================

  /// 标准缓动 - 进入
  static const Curve easeIn = Curves.easeIn;

  /// 标准缓动 - 退出
  static const Curve easeOut = Curves.easeOut;

  /// 标准缓动 - 进入退出
  static const Curve easeInOut = Curves.easeInOut;

  /// 快速缓动 - 进入
  static const Curve fastEaseIn = Curves.fastEaseInToSlowEaseOut;

  /// 线性
  static const Curve linear = Curves.linear;

  /// 减速
  static const Curve decelerate = Curves.decelerate;

  /// 加速
  static const Curve accelerate = Curves.fastOutSlowIn;

  /// 弹性 - 轻微
  static const Curve elasticOut = Curves.elasticOut;

  /// 弹性 - 进入
  static const Curve elasticIn = Curves.elasticIn;

  /// 弹性 - 进入退出
  static const Curve elasticInOut = Curves.elasticInOut;

  /// 弹跳 - 退出
  static const Curve bounceOut = Curves.bounceOut;

  /// 弹跳 - 进入
  static const Curve bounceIn = Curves.bounceIn;

  /// 弹跳 - 进入退出
  static const Curve bounceInOut = Curves.bounceInOut;

  /// 平滑 - 标准
  static const Curve smooth = Curves.easeInOutCubic;

  /// 平滑 - 强调
  static const Curve smoothEmphasis = Curves.easeInOutQuart;

  /// 快速退出慢速进入
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;

  /// 慢速退出快速进入
  static const Curve slowOutFastIn = Curves.easeInOutCirc;

  // ==================== 修仙特色曲线 ====================

  /// 灵气汇聚曲线 - 先慢后快
  static const Curve spiritualGatherCurve = Curves.easeInQuart;

  /// 境界突破曲线 - 爆发式
  static const Curve breakthroughCurve = Curves.easeOutExpo;

  /// 功法施放曲线 - 平滑有力
  static const Curve techniqueReleaseCurve = Curves.easeOutCubic;

  /// 装备发光曲线 - 脉动
  static const Curve equipmentGlowCurve = Curves.easeInOutSine;

  /// 经验飘出曲线 - 轻盈上浮
  static const Curve expFloatCurve = Curves.easeOutQuad;

  /// 伤害飘出曲线 - 弹跳
  static const Curve damageFloatCurve = Curves.easeOutBack;

  /// 水墨晕染曲线 - 渐进扩散
  static const Curve inkSpreadCurve = Curves.easeOutCirc;

  /// 符文旋转曲线 - 匀速
  static const Curve runeRotateCurve = Curves.linear;

  /// 光晕脉动曲线 - 正弦波
  static const Curve haloPulseCurve = Curves.easeInOutSine;

  /// 人物浮动曲线 - 平滑往复
  static const Curve characterFloatCurve = Curves.easeInOutSine;

  // ==================== 辅助方法 ====================

  /// 创建自定义时长
  static Duration custom(int milliseconds) =>
      Duration(milliseconds: milliseconds);

  /// 创建自定义秒数时长
  static Duration seconds(int seconds) => Duration(seconds: seconds);

  /// 根据距离计算动画时长（用于滑动动画）
  static Duration fromDistance(double distance, {double speed = 1000}) {
    final milliseconds = (distance / speed * 1000).round();
    return Duration(milliseconds: milliseconds.clamp(100, 1000));
  }

  /// 根据复杂度获取动画时长
  static Duration fromComplexity(int complexity) {
    if (complexity <= 1) return fast;
    if (complexity <= 3) return normal;
    if (complexity <= 5) return medium;
    if (complexity <= 8) return slow;
    return verySlow;
  }

  /// 创建自定义三次贝塞尔曲线
  static Curve cubicBezier(double a, double b, double c, double d) =>
      Cubic(a, b, c, d);

  /// 创建延迟曲线
  static Curve interval(double begin, double end, {Curve curve = Curves.linear}) =>
      Interval(begin, end, curve: curve);
}

/// 预定义的动画配置
class AnimationConfig {
  final Duration duration;
  final Curve curve;

  const AnimationConfig({
    required this.duration,
    required this.curve,
  });

  /// 按钮点击配置
  static const buttonPress = AnimationConfig(
    duration: AppDurations.buttonPress,
    curve: AppDurations.easeOut,
  );

  /// 页面切换配置
  static const pageTransition = AnimationConfig(
    duration: AppDurations.pageTransition,
    curve: AppDurations.smooth,
  );

  /// 对话框配置
  static const dialog = AnimationConfig(
    duration: AppDurations.dialogShow,
    curve: AppDurations.easeOut,
  );

  /// 列表项配置
  static const listItem = AnimationConfig(
    duration: AppDurations.listItem,
    curve: AppDurations.easeOut,
  );

  /// 灵气汇聚配置
  static const spiritualGather = AnimationConfig(
    duration: AppDurations.spiritualGather,
    curve: AppDurations.spiritualGatherCurve,
  );

  /// 境界突破配置
  static const breakthrough = AnimationConfig(
    duration: AppDurations.breakthrough,
    curve: AppDurations.breakthroughCurve,
  );

  /// 经验飘出配置
  static const expFloat = AnimationConfig(
    duration: AppDurations.expFloat,
    curve: AppDurations.expFloatCurve,
  );

  /// 装备发光配置
  static const equipmentGlow = AnimationConfig(
    duration: AppDurations.equipmentGlow,
    curve: AppDurations.equipmentGlowCurve,
  );
}
