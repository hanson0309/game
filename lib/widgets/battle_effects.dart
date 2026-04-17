import 'package:flutter/material.dart';

/// 飞剑特效 Widget
class FlyingSwordEffect extends StatefulWidget {
  final Offset startPosition;
  final Offset endPosition;
  final double mapScale;
  final VoidCallback onComplete;

  const FlyingSwordEffect({
    super.key,
    required this.startPosition,
    required this.endPosition,
    required this.mapScale,
    required this.onComplete,
  });

  @override
  State<FlyingSwordEffect> createState() => _FlyingSwordEffectState();
}

class _FlyingSwordEffectState extends State<FlyingSwordEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _positionAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _positionAnimation = Tween<Offset>(
      begin: widget.startPosition,
      end: widget.endPosition,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.7, 1.0, curve: Curves.easeIn),
    ));

    _controller.forward().then((_) {
      widget.onComplete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: _positionAnimation.value.dx - 15,
          top: _positionAnimation.value.dy - 15,
          child: Opacity(
            opacity: _fadeAnimation.value,
            child: Transform.rotate(
              angle: _calculateAngle(),
              child: const Icon(
                Icons.flash_on,
                color: Colors.yellow,
                size: 30,
                shadows: [
                  Shadow(
                    color: Colors.orange,
                    blurRadius: 10,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  double _calculateAngle() {
    final dx = widget.endPosition.dx - widget.startPosition.dx;
    final dy = widget.endPosition.dy - widget.startPosition.dy;
    return (dy.sign * (dx.abs() / (dx.abs() + dy.abs()))) * 0.5;
  }
}
