import 'package:flutter/material.dart';
import 'character_frame_animator.dart';

/// 地图人物组件 - 显示玩家角色
class MapCharacter extends StatefulWidget {
  final CharacterAnimState state;
  final double width;
  final double height;
  final VoidCallback? onAnimationComplete;

  const MapCharacter({
    super.key,
    this.state = CharacterAnimState.idle,
    this.width = 60,
    this.height = 60,
    this.onAnimationComplete,
  });

  @override
  State<MapCharacter> createState() => _MapCharacterState();
}

class _MapCharacterState extends State<MapCharacter> {
  @override
  Widget build(BuildContext context) {
    return CharacterFrameAnimator(
      state: widget.state,
      width: widget.width,
      height: widget.height,
      onAnimationComplete: widget.onAnimationComplete,
    );
  }
}
