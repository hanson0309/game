import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'app_colors.dart';

/// 水墨写意效果库
/// 提供水墨风格的视觉效果和装饰

/// 水墨笔触画笔
class InkBrushPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double opacity;

  InkBrushPainter({
    this.color = Colors.black,
    this.strokeWidth = 2.0,
    this.opacity = 0.3,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5);

    final path = Path();
    path.moveTo(0, size.height / 2);
    path.lineTo(size.width, size.height / 2);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 水墨晕染背景
class InkWashBackground extends StatelessWidget {
  final Widget child;
  final List<Color> colors;

  const InkWashBackground({
    super.key,
    required this.child,
    this.colors = const [
      Color(0xFF1A1D2E),
      Color(0xFF2D3142),
      Color(0xFF1A1D2E),
    ],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: child,
    );
  }
}

/// 水墨云雾效果画笔
class InkCloudPainter extends CustomPainter {
  final double opacity;

  InkCloudPainter({this.opacity = 0.05});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 5; i++) {
      final path = Path();
      final y = size.height * (0.2 + i * 0.15);

      path.moveTo(0, y);
      for (double x = 0; x <= size.width; x += 20) {
        final offsetY = y + (i * 10) * (0.5 - (x / size.width - 0.5).abs());
        path.lineTo(x, offsetY);
      }
      path.lineTo(size.width, size.height);
      path.lineTo(0, size.height);
      path.close();

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 水墨卡片装饰
class InkCardDecoration extends BoxDecoration {
  InkCardDecoration({
    Color? backgroundColor,
    double borderOpacity = 0.3,
    double blurRadius = 20.0,
  }) : super(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              (backgroundColor ?? AppColors.inkMid).withValues(alpha: 0.6),
              (backgroundColor ?? AppColors.inkDark).withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.goldPrimary.withValues(alpha: borderOpacity),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.goldPrimary.withValues(alpha: 0.15),
              blurRadius: blurRadius,
              spreadRadius: 0,
            ),
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        );
}

/// 水墨分隔线
class InkDivider extends StatelessWidget {
  final double width;
  final double height;
  final Color? color;
  final bool useGradient;

  const InkDivider({
    super.key,
    this.width = double.infinity,
    this.height = 1.0,
    this.color,
    this.useGradient = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: useGradient
          ? BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  (color ?? AppColors.goldPrimary).withValues(alpha: 0.6),
                  Colors.transparent,
                ],
              ),
            )
          : BoxDecoration(
              color: color ?? AppColors.goldPrimary.withValues(alpha: 0.3),
            ),
    );
  }
}

/// 灵气粒子效果（简化版）
class SpiritParticle extends StatelessWidget {
  final Color color;
  final double size;

  const SpiritParticle({
    super.key,
    this.color = const Color(0xFFD4AF37),
    this.size = 4.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }
}

/// 水墨渐变按钮装饰
class InkGradientButtonDecoration extends BoxDecoration {
  InkGradientButtonDecoration({
    Gradient? gradient,
    double borderRadius = 12.0,
  }) : super(
          gradient: gradient ?? AppColors.gradientGoldCyan,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: AppColors.goldPrimary.withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        );
}
