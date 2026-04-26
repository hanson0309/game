import 'package:flutter/material.dart';
import '../services/map_service.dart';

/// 简单的地图敌人组件 - 使用静态图片但添加动画效果
class SimpleMapEnemy extends StatefulWidget {
  final MapEnemy enemy;
  final bool isBeingAttacked;

  const SimpleMapEnemy({
    super.key,
    required this.enemy,
    this.isBeingAttacked = false,
  });

  @override
  State<SimpleMapEnemy> createState() => _SimpleMapEnemyState();
}

class _SimpleMapEnemyState extends State<SimpleMapEnemy>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _opacityAnimation = Tween<double>(begin: 1.0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(SimpleMapEnemy oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 受伤动画
    if (widget.enemy.isHurt && !oldWidget.enemy.isHurt) {
      _controller.forward().then((_) => _controller.reverse());
    }

    // 死亡动画
    if (widget.enemy.isDead && !oldWidget.enemy.isDead) {
      _controller.forward();
    }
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
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Opacity(
            opacity: widget.enemy.isDead ? 0.3 : _opacityAnimation.value,
            child: child,
          ),
        );
      },
      child: Image.asset(
        'assets/images/enemies/敌人1.png',
        width: 60,
        height: 60,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.red.shade700,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.red.shade900, width: 2),
            ),
            child: const Icon(Icons.bug_report, color: Colors.white, size: 24),
          );
        },
      ),
    );
  }
}
