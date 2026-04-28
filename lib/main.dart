import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'providers/game_provider.dart';
import 'services/achievement_service.dart';
import 'services/audio_service.dart';
import 'services/task_service.dart';
import 'services/shop_service.dart';
import 'services/socket_service.dart';
import 'services/boss_service.dart';
import 'services/battle_service.dart';
import 'services/map_service.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/yinian_game_screen.dart';

void main() {
  // 在发布模式下禁用所有print日志
  if (kReleaseMode) {
    debugPrint = (String? message, {int? wrapWidth}) {};
  }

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
          final socketService = SocketService();
          return socketService;
        }),
        ChangeNotifierProvider(create: (context) => MapService()),
        ChangeNotifierProxyProvider2<AchievementService, TaskService, GameProvider>(
          create: (context) {
            final gameProvider = GameProvider();
            return gameProvider;
          },
          update: (context, achievementService, taskService, gameProvider) {
            gameProvider?.setAchievementService(achievementService);
            gameProvider?.setTaskService(taskService);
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