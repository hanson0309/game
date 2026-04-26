import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

/// 人物动画状态
enum CharacterAnimState {
  idle,        // 待机
  walk,        // 行走
  attack,      // 普通攻击
  skill1,      // 技能1
  hurt,        // 受伤
  death,       // 死亡
}

/// 人物帧动画器 - 使用单独的图片文件
class CharacterFrameAnimator extends StatefulWidget {
  final CharacterAnimState state;
  final double width;
  final double height;
  final VoidCallback? onAnimationComplete;

  const CharacterFrameAnimator({
    super.key,
    required this.state,
    this.width = 60,
    this.height = 60,
    this.onAnimationComplete,
  });

  @override
  State<CharacterFrameAnimator> createState() => CharacterFrameAnimatorState();
}

class CharacterFrameAnimatorState extends State<CharacterFrameAnimator> {
  int _currentFrame = 0;
  Timer? _timer;
  CharacterAnimState? _lastState;

  @override
  void initState() {
    super.initState();
    _startAnimation();
  }

  @override
  void didUpdateWidget(CharacterFrameAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 只有状态真正改变时才重新开始动画
    if (widget.state != oldWidget.state && widget.state != _lastState) {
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

    if (kDebugMode) {
      print('[CharacterAnim] 开始动画: ${widget.state}, 帧数: ${_getAnimationConfig(widget.state).frameCount}');
    }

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

        if (kDebugMode) {
          print('[CharacterAnim] 切换到帧: $_currentFrame, 状态: ${widget.state}');
        }

        if (_currentFrame >= config.frameCount) {
          if (config.loop) {
            _currentFrame = 0;
          } else {
            _currentFrame = config.frameCount - 1;
            timer.cancel();
            if (kDebugMode) {
              print('[CharacterAnim] 动画结束: ${widget.state}');
            }
            widget.onAnimationComplete?.call();
          }
        }
      });
    });
  }

  _AnimConfig _getAnimationConfig(CharacterAnimState state) {
    switch (state) {
      case CharacterAnimState.idle:
        return _AnimConfig(
          frameCount: 1,
          frameDuration: const Duration(milliseconds: 200),
          loop: true,
        );
      case CharacterAnimState.walk:
        return _AnimConfig(
          frameCount: 4,
          frameDuration: const Duration(milliseconds: 150),
          loop: true,
        );
      case CharacterAnimState.attack:
        return _AnimConfig(
          frameCount: 2,
          frameDuration: const Duration(milliseconds: 300),
          loop: false,
        );
      case CharacterAnimState.skill1:
        return _AnimConfig(
          frameCount: 2,
          frameDuration: const Duration(milliseconds: 200),
          loop: false,
        );
      case CharacterAnimState.hurt:
        return _AnimConfig(
          frameCount: 1,
          frameDuration: const Duration(milliseconds: 400),
          loop: false,
        );
      case CharacterAnimState.death:
        return _AnimConfig(
          frameCount: 3,
          frameDuration: const Duration(milliseconds: 200),
          loop: false,
        );
    }
  }

  String _getImagePath() {
    switch (widget.state) {
      case CharacterAnimState.idle:
        return 'assets/images/characters/map_character/character1.png';
      case CharacterAnimState.walk:
        return 'assets/images/characters/map_character/character_walk${_currentFrame + 1}.png';
      case CharacterAnimState.attack:
        return 'assets/images/characters/map_character/character_attack${_currentFrame + 1}.png';
      case CharacterAnimState.skill1:
        // skill1 使用 character_attack_skill1.png 和 character_attack_skill1b.png
        return _currentFrame == 0
            ? 'assets/images/characters/map_character/character_attack_skill1.png'
            : 'assets/images/characters/map_character/character_attack_skill1b.png';
      case CharacterAnimState.hurt:
        return 'assets/images/characters/map_character/character_hurt1.png';
      case CharacterAnimState.death:
        return 'assets/images/characters/map_character/character_die${_currentFrame + 1}.png';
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
              color: Colors.blue.shade700,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.blue.shade900, width: 2),
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 24),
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
