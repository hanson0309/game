import 'dart:math';
import 'package:flutter/material.dart';

class DeathParticle {
  Offset position;
  Offset velocity;
  double life;
  double maxLife;
  double size;
  double rotation;
  double rotationSpeed;
  Color color;

  DeathParticle({
    required this.position,
    required this.velocity,
    required this.life,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.color,
  }) : maxLife = life;
}

class DeathEffect extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;

  const DeathEffect({
    super.key,
    required this.position,
    required this.onComplete,
  });

  @override
  State<DeathEffect> createState() => _DeathEffectState();
}

class _DeathEffectState extends State<DeathEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<DeathParticle> _particles = [];
  DateTime _lastUpdate = DateTime.now();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initParticles();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..addListener(_update);

    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  void _initParticles() {
    final random = Random();

    // 创建爆炸粒子
    for (int i = 0; i < 30; i++) {
      final angle = (i / 30) * 2 * pi;
      final speed = 100 + random.nextDouble() * 150;
      _particles.add(DeathParticle(
        position: widget.position,
        velocity: Offset(cos(angle), sin(angle)) * speed,
        life: 0.8 + random.nextDouble() * 0.5,
        size: 8 + random.nextDouble() * 12,
        rotation: random.nextDouble() * 2 * pi,
        rotationSpeed: (random.nextDouble() - 0.5) * 10,
        color: Color.lerp(
          Colors.grey.shade800,
          Colors.grey.shade600,
          random.nextDouble(),
        )!,
      ));
    }

    // 添加一些红色血液粒子
    for (int i = 0; i < 15; i++) {
      final angle = random.nextDouble() * 2 * pi;
      final speed = 80 + random.nextDouble() * 120;
      _particles.add(DeathParticle(
        position: widget.position,
        velocity: Offset(cos(angle), sin(angle)) * speed,
        life: 0.6 + random.nextDouble() * 0.4,
        size: 6 + random.nextDouble() * 8,
        rotation: random.nextDouble() * 2 * pi,
        rotationSpeed: (random.nextDouble() - 0.5) * 8,
        color: Color.lerp(
          Colors.red.shade900,
          Colors.red.shade700,
          random.nextDouble(),
        )!,
      ));
    }

    _initialized = true;
  }

  void _update() {
    final now = DateTime.now();
    final dt = now.difference(_lastUpdate).inMilliseconds / 1000.0;
    _lastUpdate = now;

    _particles.removeWhere((p) => p.life <= 0);

    for (final particle in _particles) {
      // 应用重力
      particle.velocity += const Offset(0, 300) * dt;
      // 应用阻力
      particle.velocity *= 0.98;
      // 更新位置
      particle.position += particle.velocity * dt;
      // 更新旋转
      particle.rotation += particle.rotationSpeed * dt;
      // 减少生命
      particle.life -= dt;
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
    if (!_initialized) return const SizedBox.shrink();

    return CustomPaint(
      painter: _DeathEffectPainter(_particles),
    );
  }
}

class _DeathEffectPainter extends CustomPainter {
  final List<DeathParticle> particles;

  _DeathEffectPainter(this.particles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final opacity = (particle.life / particle.maxLife).clamp(0.0, 1.0);

      canvas.save();
      canvas.translate(particle.position.dx, particle.position.dy);
      canvas.rotate(particle.rotation);

      // 绘制粒子阴影
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(opacity * 0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
      canvas.drawRect(
        Rect.fromCenter(
          center: const Offset(2, 2),
          width: particle.size,
          height: particle.size,
        ),
        shadowPaint,
      );

      // 绘制粒子
      final paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset.zero,
          width: particle.size,
          height: particle.size,
        ),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DeathEffectPainter oldDelegate) => true;
}
