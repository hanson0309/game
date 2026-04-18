import 'dart:math';
import 'package:flutter/material.dart';

class DarkEnergyParticle {
  Offset position;
  Offset velocity;
  double life;
  double maxLife;
  double size;
  Color color;

  DarkEnergyParticle({
    required this.position,
    required this.velocity,
    required this.life,
    required this.size,
    required this.color,
  }) : maxLife = life;
}

class DarkEnergy {
  final String id;
  Offset position;
  final Offset start;
  final Offset target;
  final double speed;
  bool hasExploded;
  final List<DarkEnergyParticle> trail = [];
  final List<DarkEnergyParticle> explosion = [];
  double progress = 0.0;
  final double arcHeight;

  DarkEnergy({
    required this.id,
    required Offset position,
    required this.target,
    this.speed = 250.0,
    this.hasExploded = false,
  })  : start = position,
        position = position,
        arcHeight = (target - position).distance * 0.25;

  bool update(double dt) {
    if (hasExploded) {
      explosion.removeWhere((p) => p.life <= 0);
      for (final particle in explosion) {
        particle.position += particle.velocity * dt;
        particle.velocity *= 0.92;
        particle.life -= dt;
      }
      return explosion.isEmpty;
    }

    final totalDistance = (target - start).distance;
    final progressIncrement = (speed * dt) / totalDistance;
    progress += progressIncrement;

    if (progress >= 1.0) {
      progress = 1.0;
      position = target;
      _explode();
      return false;
    }

    final linearX = start.dx + (target.dx - start.dx) * progress;
    final linearY = start.dy + (target.dy - start.dy) * progress;
    final arcOffset = -4 * arcHeight * progress * (progress - 1);

    position = Offset(linearX, linearY - arcOffset);

    _addTrailParticle();

    trail.removeWhere((p) => p.life <= 0);
    for (final particle in trail) {
      particle.life -= dt;
    }

    return false;
  }

  void _addTrailParticle() {
    final random = Random();
    trail.add(DarkEnergyParticle(
      position: position + Offset(
        (random.nextDouble() - 0.5) * 12,
        (random.nextDouble() - 0.5) * 12,
      ),
      velocity: Offset.zero,
      life: 0.4,
      size: 6 + random.nextDouble() * 5,
      color: Color.lerp(
        const Color(0xFF8B0000), // 暗红色
        const Color(0xFF4B0000), // 深红色
        random.nextDouble(),
      )!,
    ));
  }

  void _explode() {
    hasExploded = true;
    final random = Random();

    for (int i = 0; i < 25; i++) {
      final angle = (i / 25) * 2 * pi;
      final speed = 80 + random.nextDouble() * 120;
      explosion.add(DarkEnergyParticle(
        position: position,
        velocity: Offset(cos(angle), sin(angle)) * speed,
        life: 0.6 + random.nextDouble() * 0.4,
        size: 5 + random.nextDouble() * 7,
        color: Color.lerp(
          const Color(0xFF8B0000),
          const Color(0xFF2B0000),
          random.nextDouble(),
        )!,
      ));
    }
  }
}

class DarkEnergyEffect extends StatefulWidget {
  final Offset start;
  final Offset target;
  final VoidCallback onComplete;

  const DarkEnergyEffect({
    super.key,
    required this.start,
    required this.target,
    required this.onComplete,
  });

  @override
  State<DarkEnergyEffect> createState() => _DarkEnergyEffectState();
}

class _DarkEnergyEffectState extends State<DarkEnergyEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late DarkEnergy _darkEnergy;
  DateTime _lastUpdate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _darkEnergy = DarkEnergy(
      id: 'dark_energy_${DateTime.now().millisecondsSinceEpoch}',
      position: widget.start,
      target: widget.target,
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..addListener(_update);

    _controller.forward();
  }

  void _update() {
    final now = DateTime.now();
    final dt = now.difference(_lastUpdate).inMilliseconds / 1000.0;
    _lastUpdate = now;

    final isDone = _darkEnergy.update(dt);
    if (isDone) {
      widget.onComplete();
    }

    setState(() {});
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DarkEnergyPainter(_darkEnergy),
    );
  }
}

class _DarkEnergyPainter extends CustomPainter {
  final DarkEnergy darkEnergy;

  _DarkEnergyPainter(this.darkEnergy);

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制拖尾粒子
    for (final particle in darkEnergy.trail) {
      final opacity = (particle.life / particle.maxLife).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = particle.color.withOpacity(opacity * 0.7)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(particle.position, particle.size, paint);
    }

    if (!darkEnergy.hasExploded) {
      // 绘制暗红色外发光
      final glowPaint = Paint()
        ..color = const Color(0xFF8B0000).withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
      canvas.drawCircle(darkEnergy.position, 22, glowPaint);

      // 绘制暗影脉动效果
      final pulsePaint = Paint()
        ..color = const Color(0xFF2B0000).withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12);
      canvas.drawCircle(darkEnergy.position, 16, pulsePaint);

      // 绘制能量球核心
      final gradient = RadialGradient(
        colors: [
          const Color(0xFFFF0000).withOpacity(0.9), // 亮红色中心
          const Color(0xFF8B0000), // 暗红色
          const Color(0xFF2B0000).withOpacity(0.8), // 深红色边缘
        ],
        stops: const [0.0, 0.6, 1.0],
      );
      final paint = Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(center: darkEnergy.position, radius: 14),
        );
      canvas.drawCircle(darkEnergy.position, 14, paint);

      // 绘制暗影纹理
      final texturePaint = Paint()
        ..color = const Color(0xFF000000).withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawCircle(darkEnergy.position, 10, texturePaint);
      canvas.drawCircle(darkEnergy.position, 6, texturePaint);
    }

    // 绘制爆炸粒子
    for (final particle in darkEnergy.explosion) {
      final opacity = (particle.life / particle.maxLife).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(particle.position, particle.size * opacity, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DarkEnergyPainter oldDelegate) => true;
}
