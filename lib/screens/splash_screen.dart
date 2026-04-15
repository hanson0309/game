import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/game_provider.dart';
import '../services/socket_service.dart';
import '../services/api_service.dart';
import 'login_screen.dart';
import 'yinian_game_screen.dart';

/// 启动检查界面
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkRegistration();
  }

  Future<void> _checkRegistration() async {
    // 启动时预连接 Socket（避免登录时的冷启动等待）
    if (mounted) {
      debugPrint('🔌 [Splash] 启动时预连接 Socket...');
      final socketService = Provider.of<SocketService>(context, listen: false);
      socketService.preconnect(ApiService.socketUrl);
    }

    // 等待一小段时间显示启动画面
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // 检查是否已注册
    final prefs = await SharedPreferences.getInstance();
    final playerId = prefs.getString('cloud_player_id');
    final playerName = prefs.getString('player_name');

    if (playerId != null && playerName != null) {
      // 已注册，初始化游戏数据后进入游戏
      final gameProvider = Provider.of<GameProvider>(context, listen: false);
      await gameProvider.initializeGame();
      
      if (!mounted) return;
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const YinianGameScreen()),
      );
    } else {
      // 未登录，进入登录界面
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.purple.shade900,
              Colors.blue.shade900,
              Colors.black,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 游戏图标
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.amber.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 100,
                  color: Colors.amber,
                ),
              ),
              const SizedBox(height: 30),
              
              // 游戏标题
              const Text(
                '修仙之路',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Colors.amber,
                      blurRadius: 20,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 60),
              
              // 加载指示器
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.amber),
              ),
              const SizedBox(height: 20),
              Text(
                '正在启动...',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
