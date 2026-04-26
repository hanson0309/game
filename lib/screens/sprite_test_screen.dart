import 'package:flutter/material.dart';
import '../widgets/simple_frame_animator.dart';

/// Sprite动画测试页面
class SpriteTestScreen extends StatefulWidget {
  const SpriteTestScreen({super.key});

  @override
  State<SpriteTestScreen> createState() => _SpriteTestScreenState();
}

class _SpriteTestScreenState extends State<SpriteTestScreen> {
  EnemyAnimState _currentState = EnemyAnimState.idle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('敌人动画测试'),
        backgroundColor: Colors.purple,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.purple.shade900, Colors.black],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 动画显示区域
            Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                border: Border.all(color: Colors.cyan, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: SimpleFrameAnimator(
                  state: _currentState,
                  width: 200,
                  height: 200,
                ),
              ),
            ),

            const SizedBox(height: 32),

            // 状态显示
            Text(
              '当前状态: ${_getStateName(_currentState)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 32),

            // 控制按钮
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _buildButton('待机', EnemyAnimState.idle, Colors.blue),
                _buildButton('行走', EnemyAnimState.walk, Colors.green),
                _buildButton('攻击', EnemyAnimState.attack, Colors.red),
                _buildButton('受伤', EnemyAnimState.hurt, Colors.orange),
                _buildButton('死亡', EnemyAnimState.death, Colors.grey),
              ],
            ),

            const SizedBox(height: 32),

            // 说明文字
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                '点击按钮切换动画状态\n使用手动切割的单独图片文件',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildButton(String label, EnemyAnimState state, Color color) {
    final isActive = _currentState == state;
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _currentState = state;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? color : color.withOpacity(0.5),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      ),
      child: Text(label),
    );
  }

  String _getStateName(EnemyAnimState state) {
    switch (state) {
      case EnemyAnimState.idle:
        return '待机';
      case EnemyAnimState.walk:
        return '行走';
      case EnemyAnimState.attack:
        return '攻击';
      case EnemyAnimState.hurt:
        return '受伤';
      case EnemyAnimState.death:
        return '死亡';
    }
  }
}
