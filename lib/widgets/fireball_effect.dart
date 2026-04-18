import 'dart:math';
import 'package:flutter/material.dart';

class Particle {
  Offset position;
  Offset velocity;
  double life;
  double maxLife;
  double size;
  Color color;

  Particle({
    required this.position,
    required this.velocity,
    required this.life,
    required this.size,
    required this.color,
  }) : maxLife = life;
}

class Fireball {
  final String id;
  Offset position;
  final Offset start;
  final Offset target;
  final double speed;
  bool hasExploded;
  final List<Particle> trail = [];
  final List<Particle> explosion = [];
  double progress = 0.0; // 0.0 到 1.0 的进度
  final double arcHeight; // 弧线高度

  Fireball({
    required this.id,
    required Offset position,
    required this.target,
    this.speed = 300.0,
    this.hasExploded = false,
  })  : start = position,
        position = position,
        arcHeight = (target - position).distance * 0.3; // 弧线高度为距离的30%

  bool update(double dt) {
    if (hasExploded) {
      // 更新爆炸粒子
      explosion.removeWhere((p) => p.life <= 0);
      for (final particle in explosion) {
        particle.position += particle.velocity * dt;
        particle.velocity *= 0.95; // 阻力
        particle.life -= dt;
      }
      return explosion.isEmpty;
    }

    // 计算总距离和进度
    final totalDistance = (target - start).distance;
    final progressIncrement = (speed * dt) / totalDistance;
    progress += progressIncrement;

    if (progress >= 1.0) {
      // 到达目标，触发爆炸
      progress = 1.0;
      position = target;
      _explode();
      return false;
    }

    // 使用抛物线计算位置
    final linearX = start.dx + (target.dx - start.dx) * progress;
    final linearY = start.dy + (target.dy - start.dy) * progress;

    // 抛物线公式：y = -4h * x * (x - 1)，其中 h 是最高点
    final arcOffset = -4 * arcHeight * progress * (progress - 1);

    position = Offset(linearX, linearY - arcOffset);

    // 添加拖尾粒子
    _addTrailParticle();

    // 更新拖尾粒子
    trail.removeWhere((p) => p.life <= 0);
    for (final particle in trail) {
      particle.life -= dt;
    }

    return false;
  }

  void _addTrailParticle() {
    final random = Random();
    trail.add(Particle(
      position: position + Offset(
        (random.nextDouble() - 0.5) * 10,
        (random.nextDouble() - 0.5) * 10,
      ),
      velocity: Offset.zero,
      life: 0.3,
      size: 8 + random.nextDouble() * 4,
      color: Color.lerp(
        Colors.orange,
        Colors.red,
        random.nextDouble(),
      )!,
    ));
  }

  void _explode() {
    hasExploded = true;
    final random = Random();

    // 创建爆炸粒子
    for (int i = 0; i < 20; i++) {
      final angle = (i / 20) * 2 * pi;
      final speed = 100 + random.nextDouble() * 100;
      explosion.add(Particle(
        position: position,
        velocity: Offset(cos(angle), sin(angle)) * speed,
        life: 0.5 + random.nextDouble() * 0.3,
        size: 6 + random.nextDouble() * 6,
        color: Color.lerp(
          Colors.orange,
          Colors.yellow,
          random.nextDouble(),
        )!,
      ));
    }
  }
}

class FireballEffect extends StatefulWidget {
  final Offset start;
  final Offset target;
  final VoidCallback onComplete;

  const FireballEffect({
    super.key,
    required this.start,
    required this.target,
    required this.onComplete,
  });

  @override
  State<FireballEffect> createState() => _FireballEffectState();
}

class _FireballEffectState extends State<FireballEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Fireball _fireball;
  DateTime _lastUpdate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _fireball = Fireball(
      id: 'fireball_${DateTime.now().millisecondsSinceEpoch}',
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

    final isDone = _fireball.update(dt);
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
      painter: _FireballPainter(_fireball),
    );
  }
}

class _FireballPainter extends CustomPainter {
  final Fireball fireball;

  _FireballPainter(this.fireball);

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制拖尾粒子
    for (final particle in fireball.trail) {
      final opacity = (particle.life / particle.maxLife).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = particle.color.withOpacity(opacity * 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(particle.position, particle.size, paint);
    }

    if (!fireball.hasExploded) {
      // 绘制火球外发光
      final glowPaint = Paint()
        ..color = Colors.orange.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
      canvas.drawCircle(fireball.position, 20, glowPaint);

      // 绘制火球核心
      final gradient = RadialGradient(
        colors: [
          Colors.yellow,
          Colors.orange,
          Colors.red.withOpacity(0.8),
        ],
        stops: const [0.0, 0.5, 1.0],
      );
      final paint = Paint()
        ..shader = gradient.createShader(
          Rect.fromCircle(center: fireball.position, radius: 12),
        );
      canvas.drawCircle(fireball.position, 12, paint);
    }

    // 绘制爆炸粒子
    for (final particle in fireball.explosion) {
      final opacity = (particle.life / particle.maxLife).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawCircle(particle.position, particle.size * opacity, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FireballPainter oldDelegate) => true;
}
