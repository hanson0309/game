import 'package:flutter/material.dart';
import '../widgets/character_frame_animator.dart';

/// 人物动画测试页面
class CharacterAnimationTestScreen extends StatefulWidget {
  const CharacterAnimationTestScreen({super.key});

  @override
  State<CharacterAnimationTestScreen> createState() =>
      _CharacterAnimationTestScreenState();
}

class _CharacterAnimationTestScreenState
    extends State<CharacterAnimationTestScreen> {
  CharacterAnimState _currentState = CharacterAnimState.idle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('人物动画测试'),
        backgroundColor: Colors.blue.shade800,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade900, Colors.blue.shade700],
          ),
        ),
        child: Column(
          children: [
            // 动画显示区域
            Expanded(
              flex: 2,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white24, width: 2),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _getStateName(_currentState),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      CharacterFrameAnimator(
                        state: _currentState,
                        width: 120,
                        height: 120,
                        onAnimationComplete: () {
                          // 非循环动画完成后返回待机状态
                          if (_currentState == CharacterAnimState.attack ||
                              _currentState == CharacterAnimState.skill1 ||
                              _currentState == CharacterAnimState.hurt) {
                            setState(() {
                              _currentState = CharacterAnimState.idle;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // 控制按钮区域
            Expanded(
              flex: 1,
              child: Container(
                padding: const EdgeInsets.all(20),
                child: GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  children: [
                    _buildAnimButton(
                      '待机',
                      CharacterAnimState.idle,
                      Icons.person,
                      Colors.blue,
                    ),
                    _buildAnimButton(
                      '行走',
                      CharacterAnimState.walk,
                      Icons.directions_walk,
                      Colors.green,
                    ),
                    _buildAnimButton(
                      '攻击',
                      CharacterAnimState.attack,
                      Icons.flash_on,
                      Colors.orange,
                    ),
                    _buildAnimButton(
                      '技能1',
                      CharacterAnimState.skill1,
                      Icons.auto_awesome,
                      Colors.purple,
                    ),
                    _buildAnimButton(
                      '受伤',
                      CharacterAnimState.hurt,
                      Icons.favorite_border,
                      Colors.red,
                    ),
                    _buildAnimButton(
                      '死亡',
                      CharacterAnimState.death,
                      Icons.close,
                      Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimButton(
    String label,
    CharacterAnimState state,
    IconData icon,
    Color color,
  ) {
    final isSelected = _currentState == state;
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _currentState = state;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? color : color.withOpacity(0.5),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.all(10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30),
          const SizedBox(height: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  String _getStateName(CharacterAnimState state) {
    switch (state) {
      case CharacterAnimState.idle:
        return '待机';
      case CharacterAnimState.walk:
        return '行走';
      case CharacterAnimState.attack:
        return '普通攻击';
      case CharacterAnimState.skill1:
        return '技能攻击1';
      case CharacterAnimState.hurt:
        return '受伤';
      case CharacterAnimState.death:
        return '死亡';
    }
  }
}
