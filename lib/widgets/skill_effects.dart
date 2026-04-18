import 'dart:math';
import 'package:flutter/material.dart';

// 雷电特效 - 聚气诀
class ThunderEffect extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;

  const ThunderEffect({
    super.key,
    required this.position,
    required this.onComplete,
  });

  @override
  State<ThunderEffect> createState() => _ThunderEffectState();
}

class _ThunderEffectState extends State<ThunderEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<Offset> _lightningBolts = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _generateLightning();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addListener(() {
        setState(() {});
      });
    _controller.forward().then((_) => widget.onComplete());
  }

  void _generateLightning() {
    for (int i = 0; i < 8; i++) {
      final angle = (i / 8) * 2 * pi;
      final distance = 60 + _random.nextDouble() * 40;
      _lightningBolts.add(
        widget.position + Offset(cos(angle), sin(angle)) * distance,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ThunderPainter(
        widget.position,
        _lightningBolts,
        _controller.value,
      ),
    );
  }
}

class _ThunderPainter extends CustomPainter {
  final Offset center;
  final List<Offset> bolts;
  final double progress;

  _ThunderPainter(this.center, this.bolts, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    // 绘制中心发光
    final glowPaint = Paint()
      ..color = Colors.cyan.withOpacity(opacity * 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);
    canvas.drawCircle(center, 30, glowPaint);

    // 绘制闪电
    final lightningPaint = Paint()
      ..color = Colors.cyan.withOpacity(opacity)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (final bolt in bolts) {
      canvas.drawLine(center, bolt, lightningPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _ThunderPainter oldDelegate) => true;
}

// 灵力冲击特效
class SpiritStrikeEffect extends StatefulWidget {
  final Offset start;
  final Offset target;
  final VoidCallback onComplete;

  const SpiritStrikeEffect({
    super.key,
    required this.start,
    required this.target,
    required this.onComplete,
  });

  @override
  State<SpiritStrikeEffect> createState() => _SpiritStrikeEffectState();
}

class _SpiritStrikeEffectState extends State<SpiritStrikeEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Offset _position;
  final List<Offset> _trail = [];

  @override
  void initState() {
    super.initState();
    _position = widget.start;
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..addListener(_update);
    _controller.forward().then((_) => widget.onComplete());
  }

  void _update() {
    setState(() {
      _position = Offset.lerp(widget.start, widget.target, _controller.value)!;
      _trail.add(_position);
      if (_trail.length > 10) _trail.removeAt(0);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SpiritStrikePainter(_position, _trail, _controller.value),
    );
  }
}

class _SpiritStrikePainter extends CustomPainter {
  final Offset position;
  final List<Offset> trail;
  final double progress;

  _SpiritStrikePainter(this.position, this.trail, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    // 绘制拖尾
    for (int i = 0; i < trail.length; i++) {
      final opacity = (i / trail.length) * (1.0 - progress);
      final paint = Paint()
        ..color = Colors.purple.withOpacity(opacity * 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(trail[i], 15, paint);
    }

    // 绘制主体
    final glowPaint = Paint()
      ..color = Colors.purple.withOpacity(0.6)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(position, 20, glowPaint);

    final corePaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.white, Colors.purple, Colors.deepPurple],
      ).createShader(Rect.fromCircle(center: position, radius: 15));
    canvas.drawCircle(position, 15, corePaint);
  }

  @override
  bool shouldRepaint(covariant _SpiritStrikePainter oldDelegate) => true;
}

// 烈焰爆发特效
class FlameBurstEffect extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;

  const FlameBurstEffect({
    super.key,
    required this.position,
    required this.onComplete,
  });

  @override
  State<FlameBurstEffect> createState() => _FlameBurstEffectState();
}

class _FlameBurstEffectState extends State<FlameBurstEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_FlameParticle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _generateParticles();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..addListener(_update);
    _controller.forward().then((_) => widget.onComplete());
  }

  void _generateParticles() {
    for (int i = 0; i < 50; i++) {
      final angle = _random.nextDouble() * 2 * pi;
      final speed = 50 + _random.nextDouble() * 150;
      _particles.add(_FlameParticle(
        position: widget.position,
        velocity: Offset(cos(angle), sin(angle)) * speed,
        size: 8 + _random.nextDouble() * 12,
        color: Color.lerp(Colors.orange, Colors.red, _random.nextDouble())!,
      ));
    }
  }

  void _update() {
    setState(() {
      for (final particle in _particles) {
        particle.position += particle.velocity * 0.016;
        particle.velocity *= 0.95;
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FlameBurstPainter(_particles, _controller.value),
    );
  }
}

class _FlameParticle {
  Offset position;
  Offset velocity;
  final double size;
  final Color color;

  _FlameParticle({
    required this.position,
    required this.velocity,
    required this.size,
    required this.color,
  });
}

class _FlameBurstPainter extends CustomPainter {
  final List<_FlameParticle> particles;
  final double progress;

  _FlameBurstPainter(this.particles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (final particle in particles) {
      final paint = Paint()
        ..color = particle.color.withOpacity(opacity)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(particle.position, particle.size, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FlameBurstPainter oldDelegate) => true;
}

// 冥想术特效
class MeditationEffect extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;

  const MeditationEffect({
    super.key,
    required this.position,
    required this.onComplete,
  });

  @override
  State<MeditationEffect> createState() => _MeditationEffectState();
}

class _MeditationEffectState extends State<MeditationEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..addListener(() => setState(() {}));
    _controller.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MeditationPainter(widget.position, _controller.value),
    );
  }
}

class _MeditationPainter extends CustomPainter {
  final Offset position;
  final double progress;

  _MeditationPainter(this.position, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final radius = 30 + progress * 40;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    for (int i = 0; i < 3; i++) {
      final r = radius + i * 15;
      final paint = Paint()
        ..color = Colors.green.withOpacity(opacity * 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(position, r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MeditationPainter oldDelegate) => true;
}

// 金刚不坏身特效
class IronBodyEffect extends StatefulWidget {
  final Offset position;
  final VoidCallback onComplete;

  const IronBodyEffect({
    super.key,
    required this.position,
    required this.onComplete,
  });

  @override
  State<IronBodyEffect> createState() => _IronBodyEffectState();
}

class _IronBodyEffectState extends State<IronBodyEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..addListener(() => setState(() {}));
    _controller.forward().then((_) => widget.onComplete());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _IronBodyPainter(widget.position, _controller.value),
    );
  }
}

class _IronBodyPainter extends CustomPainter {
  final Offset position;
  final double progress;

  _IronBodyPainter(this.position, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final opacity = (1.0 - progress).clamp(0.0, 1.0);

    // 绘制金色护盾
    final shieldPaint = Paint()
      ..color = Colors.amber.withOpacity(opacity * 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawCircle(position, 50, shieldPaint);

    // 绘制金色光芒
    final glowPaint = Paint()
      ..color = Colors.amber.withOpacity(opacity * 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
    canvas.drawCircle(position, 45, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _IronBodyPainter oldDelegate) => true;
}
