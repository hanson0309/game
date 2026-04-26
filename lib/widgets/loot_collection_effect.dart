import 'package:flutter/material.dart';
import 'dart:math' as math;

class LootCollectionEffect extends StatefulWidget {
  final Offset startPosition;
  final Offset targetPosition;
  final IconData icon;
  final Color color;
  final String? iconPath;
  final VoidCallback onComplete;

  const LootCollectionEffect({
    super.key,
    required this.startPosition,
    required this.targetPosition,
    required this.icon,
    required this.color,
    this.iconPath,
    required this.onComplete,
  });

  @override
  State<LootCollectionEffect> createState() => _LootCollectionEffectState();
}

class _LootCollectionEffectState extends State<LootCollectionEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _moveAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _moveAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInCubic,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.0, end: 1.2)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 1.2, end: 0.3)
            .chain(CurveTween(curve: Curves.easeIn)),
        weight: 70,
      ),
    ]).animate(_controller);

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: math.pi * 2,
    ).animate(_controller);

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
        final dx = widget.startPosition.dx +
            (widget.targetPosition.dx - widget.startPosition.dx) * _moveAnimation.value;
        final dy = widget.startPosition.dy +
            (widget.targetPosition.dy - widget.startPosition.dy) * _moveAnimation.value;

        return Positioned(
          left: dx - 20,
          top: dy - 20,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Transform.rotate(
              angle: _rotationAnimation.value,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: widget.iconPath != null ? Colors.transparent : widget.color.withOpacity(0.9),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withOpacity(0.6),
                      blurRadius: 12,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: widget.iconPath != null
                    ? ClipOval(
                        child: Image.asset(
                          widget.iconPath!,
                          width: 40,
                          height: 40,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              widget.icon,
                              color: Colors.white,
                              size: 24,
                            );
                          },
                        ),
                      )
                    : Icon(
                        widget.icon,
                        color: Colors.white,
                        size: 24,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class LootCollectionBurst extends StatefulWidget {
  final Offset position;
  final Color color;
  final VoidCallback onComplete;

  const LootCollectionBurst({
    super.key,
    required this.position,
    required this.color,
    required this.onComplete,
  });

  @override
  State<LootCollectionBurst> createState() => _LootCollectionBurstState();
}

class _LootCollectionBurstState extends State<LootCollectionBurst>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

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
          left: widget.position.dx - 40,
          top: widget.position.dy - 40,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.color,
                    width: 3,
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.add_circle,
                    color: widget.color,
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
