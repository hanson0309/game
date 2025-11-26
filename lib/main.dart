import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/game_provider.dart';
import 'services/achievement_service.dart';
import 'services/audio_service.dart';
import 'services/task_service.dart';
import 'services/shop_service.dart';
import 'services/battle_service.dart';
import 'services/map_service.dart';
import 'services/socket_service.dart';
import 'services/boss_service.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/yinian_game_screen.dart';

void main() {
  runApp(const XiuXianApp());
}

class XiuXianApp extends StatelessWidget {
  const XiuXianApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AudioService()..initialize()),
        ChangeNotifierProvider(create: (context) => AchievementService()..initializeAchievements()),
        ChangeNotifierProvider(create: (context) => TaskService()..initializeTasks()),
        ChangeNotifierProvider(create: (context) => ShopService()..initializeShops()),
        ChangeNotifierProvider(create: (context) => BossService()),
        ChangeNotifierProvider(create: (context) => BattleService()),
        ChangeNotifierProvider(create: (context) {
          // 初始化Socket.IO服务
          final socketService = SocketService();
          // 在登录后连接，这里先创建实例
          return socketService;
        }),
        ChangeNotifierProxyProvider<BattleService, MapService>(
          create: (context) => MapService(context.read<BattleService>()),
          update: (context, battleService, mapService) => MapService(battleService),
        ),
        ChangeNotifierProxyProvider4<AchievementService, TaskService, BattleService, MapService, GameProvider>(
          create: (context) {
            final gameProvider = GameProvider();
            // 不要在这里初始化，让SplashScreen或注册页面来决定何时初始化
            return gameProvider;
          },
          update: (context, achievementService, taskService, battleService, mapService, gameProvider) {
            gameProvider?.setAchievementService(achievementService);
            gameProvider?.setTaskService(taskService);
            gameProvider?.setBattleService(battleService);
            return gameProvider!;
          },
        ),
      ],
      child: MaterialApp(
        title: '修仙之路',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFe94560),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
          '/home': (context) => const YinianGameScreen(),
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
//testing pull