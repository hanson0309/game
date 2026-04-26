import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

/// 人物动画状态
enum CharacterAnimState {
  idle,
  walk,
  attack,
  skill1,
  hurt,
  death,
}

/// 稳定的人物帧动画器 - 使用 AnimationController 而不是 Timer
class StableCharacterAnimator extends StatefulWidget {
  final CharacterAnimState state;
  final double width;
  final double height;

  const StableCharacterAnimator({
    super.key,
    required this.state,
    this.width = 60,
    this.height = 60,
  });

  @override
  State<StableCharacterAnimator> createState() => _StableCharacterAnimatorState();
}

class _StableCharacterAnimatorState extends State<StableCharacterAnimator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  CharacterAnimState? _lastState;
  int _currentFrame = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    )..addListener(_onAnimationTick);
    _startAnimation();
  }

  @override
  void didUpdateWidget(StableCharacterAnimator oldWidget) {
    super.didUpdateWidget(oldWidget);
    // 只有状态真正改变时才重新开始动画
    if (widget.state != _lastState) {
      _startAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startAnimation() {
    _lastState = widget.state;
    _currentFrame = 0;

    final config = _getAnimationConfig(widget.state);

    if (config.frameCount <= 1) {
      // 单帧动画
      _controller.stop();
      if (mounted) setState(() {});
      return;
    }

    // 多帧动画
    _controller.duration = config.frameDuration;

    if (config.loop) {
      _controller.repeat();
    } else {
      // 不循环的动画，播放一次后停在最后一帧
      _controller.forward(from: 0.0).then((_) {
        if (mounted) {
          setState(() {
            _currentFrame = config.frameCount - 1;
          });
        }
      });
    }
  }

  void _onAnimationTick() {
    final config = _getAnimationConfig(widget.state);
    final newFrame = (_controller.value * config.frameCount).floor();

    if (newFrame != _currentFrame) {
      if (mounted) {
        setState(() {
          _currentFrame = newFrame.clamp(0, config.frameCount - 1);
        });
      }
    }
  }

  _AnimConfig _getAnimationConfig(CharacterAnimState state) {
    switch (state) {
      case CharacterAnimState.idle:
        return _AnimConfig(frameCount: 1, frameDuration: const Duration(milliseconds: 200), loop: true);
      case CharacterAnimState.walk:
        return _AnimConfig(frameCount: 4, frameDuration: const Duration(milliseconds: 600), loop: true);
      case CharacterAnimState.attack:
        return _AnimConfig(frameCount: 2, frameDuration: const Duration(milliseconds: 1000), loop: false); // 延长到1秒
      case CharacterAnimState.skill1:
        return _AnimConfig(frameCount: 2, frameDuration: const Duration(milliseconds: 400), loop: false);
      case CharacterAnimState.hurt:
        return _AnimConfig(frameCount: 1, frameDuration: const Duration(milliseconds: 800), loop: false);
      case CharacterAnimState.death:
        return _AnimConfig(frameCount: 3, frameDuration: const Duration(milliseconds: 600), loop: false);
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
    return Image.asset(
      _getImagePath(),
      width: widget.width,
      height: widget.height,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: widget.width,
          height: widget.height,
          color: Colors.red.withOpacity(0.3),
          child: const Icon(Icons.error, color: Colors.white),
        );
      },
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
