import 'package:flutter/material.dart';
import '../services/map_service.dart';
import 'simple_frame_animator.dart';

/// 地图上的敌人Sprite组件
class MapEnemySprite extends StatefulWidget {
  final MapEnemy enemy;
  final bool isBeingAttacked;

  const MapEnemySprite({
    super.key,
    required this.enemy,
    this.isBeingAttacked = false,
  });

  @override
  State<MapEnemySprite> createState() => _MapEnemySpriteState();
}

class _MapEnemySpriteState extends State<MapEnemySprite> {
  EnemyAnimState _currentState = EnemyAnimState.idle;
  DateTime? _lastHurtTime;
  DateTime? _lastAttackTime;

  @override
  void initState() {
    super.initState();
    _updateAnimationState();
  }

  @override
  void didUpdateWidget(MapEnemySprite oldWidget) {
    super.didUpdateWidget(oldWidget);

    // 检测死亡
    if (widget.enemy.isDead && !oldWidget.enemy.isDead) {
      setState(() => _currentState = EnemyAnimState.death);
      return;
    }

    // 检测攻击 - 使用lastAnimationChange时间戳
    if (widget.enemy.isAttacking &&
        widget.enemy.lastAnimationChange != null &&
        widget.enemy.lastAnimationChange != _lastAttackTime) {
      _lastAttackTime = widget.enemy.lastAnimationChange;
      setState(() => _currentState = EnemyAnimState.attack);

      // 300ms后返回待机或行走
      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && !widget.enemy.isDead) {
          setState(() {
            if (widget.enemy.targetPosition != null) {
              _currentState = EnemyAnimState.walk;
            } else {
              _currentState = EnemyAnimState.idle;
            }
          });
        }
      });
      return;
    }

    // 检测受伤 - 使用lastAnimationChange时间戳来判断是否是新的受伤
    if (widget.enemy.isHurt &&
        widget.enemy.lastAnimationChange != null &&
        widget.enemy.lastAnimationChange != _lastHurtTime) {
      _lastHurtTime = widget.enemy.lastAnimationChange;
      setState(() => _currentState = EnemyAnimState.hurt);

      // 400ms后返回待机或行走
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted && !widget.enemy.isDead) {
          setState(() {
            if (widget.enemy.targetPosition != null) {
              _currentState = EnemyAnimState.walk;
            } else {
              _currentState = EnemyAnimState.idle;
            }
          });
        }
      });
      return;
    }

    // 正常状态切换
    if (!widget.enemy.isDead && !widget.enemy.isHurt && !widget.enemy.isAttacking) {
      if (widget.enemy.targetPosition != null) {
        if (_currentState != EnemyAnimState.walk) {
          setState(() => _currentState = EnemyAnimState.walk);
        }
      } else {
        if (_currentState == EnemyAnimState.walk) {
          setState(() => _currentState = EnemyAnimState.idle);
        }
      }
    }
  }

  void _updateAnimationState() {
    if (widget.enemy.isDead) {
      _currentState = EnemyAnimState.death;
    } else if (widget.enemy.isAttacking) {
      _currentState = EnemyAnimState.attack;
      _lastAttackTime = widget.enemy.lastAnimationChange;
    } else if (widget.enemy.isHurt) {
      _currentState = EnemyAnimState.hurt;
      _lastHurtTime = widget.enemy.lastAnimationChange;
    } else if (widget.enemy.targetPosition != null) {
      _currentState = EnemyAnimState.walk;
    } else {
      _currentState = EnemyAnimState.idle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SimpleFrameAnimator(
      state: _currentState,
      width: 60,
      height: 60,
    );
  }
}
