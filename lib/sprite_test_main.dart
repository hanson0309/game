import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/audio_service.dart';
import 'dev_tools_menu.dart';

void main() {
  runApp(const SpriteTestApp());
}

class SpriteTestApp extends StatelessWidget {
  const SpriteTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AudioService()),
      ],
      child: MaterialApp(
        title: 'Sprite动画测试',
        theme: ThemeData.dark(),
        home: const DevToolsMenu(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
