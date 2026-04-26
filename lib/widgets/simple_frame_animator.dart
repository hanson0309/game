import 'dart:async';
import 'package:flutter/material.dart';

/// 敌人动画状态
enum EnemyAnimState {
  idle,   // 待机
  walk,   // 行走
  hurt,   // 受伤
  attack, // 攻击
  death,  // 死亡
}

/// 简单帧动画器 - 使用单独的图片文件
class SimpleFrameAnimator extends StatefulWidget {
  final EnemyAnimState state;
  final double width;
  final double height;
  final VoidCallback? onAnimationComplete;

  const SimpleFrameAnimator({
    super.key,
    required this.state,
    this.width = 60,
    this.height = 60,
    this.onAnimationComplete,
  });

  @override
  State<SimpleFrameAnimator> createState() => SimpleFrameAnimatorState();
}

class SimpleFrameAnimatorState extends State<SimpleFrameAnimator> {
  int _currentFrame = 0;
  Timer? _timer;
  EnemyAnimState? _lastState;

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  @override
  void didUpdateWidget(SimpleFrameAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) {
      _startAnimation();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startAnimation() {
    _timer?.cancel();
    _currentFrame = 0;
    _lastState = widget.state;

    final config = _getAnimationConfig(widget.state);

    if (config.frameCount <= 1) {
      // 单帧动画,不需要定时器
      setState(() {});
      return;
    }

    // 多帧动画
    _timer = Timer.periodic(config.frameDuration, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _currentFrame++;

        if (_currentFrame >= config.frameCount) {
          if (config.loop) {
            _currentFrame = 0;
          } else {
            _currentFrame = config.frameCount - 1;
            timer.cancel();
            widget.onAnimationComplete?.call();
          }
        }
      });
    });
  }

  _AnimConfig _getAnimationConfig(EnemyAnimState state) {
    switch (state) {
      case EnemyAnimState.idle:
        return _AnimConfig(
          frameCount: 1,
          frameDuration: const Duration(milliseconds: 200),
          loop: true,
        );
      case EnemyAnimState.walk:
        return _AnimConfig(
          frameCount: 5,
          frameDuration: const Duration(milliseconds: 200),
          loop: true,
        );
      case EnemyAnimState.hurt:
        return _AnimConfig(
          frameCount: 1,
          frameDuration: const Duration(milliseconds: 400),
          loop: false,
        );
      case EnemyAnimState.attack:
        return _AnimConfig(
          frameCount: 2,
          frameDuration: const Duration(milliseconds: 150),
          loop: false,
        );
      case EnemyAnimState.death:
        return _AnimConfig(
          frameCount: 2,
          frameDuration: const Duration(milliseconds: 200),
          loop: false,
        );
    }
  }

  String _getImagePath() {
    switch (widget.state) {
      case EnemyAnimState.idle:
        return 'assets/images/enemies/enamry_1.png';
      case EnemyAnimState.walk:
        return 'assets/images/enemies/enamry_walk${_currentFrame + 1}.png';
      case EnemyAnimState.hurt:
        return 'assets/images/enemies/enamry_hurt.png';
      case EnemyAnimState.attack:
        return 'assets/images/enemies/enamry_attak${_currentFrame + 1}.png';
      case EnemyAnimState.death:
        return 'assets/images/enemies/enamry_die${_currentFrame + 1}.png';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.01), // 几乎透明的背景
      ),
      child: Image.asset(
        _getImagePath(),
        width: widget.width,
        height: widget.height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.none, // 像素风格
        errorBuilder: (context, error, stackTrace) {
          // 降级显示
          return Container(
            width: widget.width,
            height: widget.height,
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

class _AnimConfig {
  final int frameCount;
  final Duration frameDuration;
  final bool loop;

  _AnimConfig({
    required this.frameCount,
    required this.frameDuration,
    required this.loop,
  });
}
