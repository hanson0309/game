import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../widgets/equipment_panel.dart';
import '../widgets/inventory_dialog.dart';
import '../widgets/character_stats_panel.dart';
import '../widgets/health_mana_bar.dart';
import '../l10n/app_localizations.dart';
import '../utils/model_localizations.dart';

class CharacterInfoScreen extends StatefulWidget {
  const CharacterInfoScreen({super.key});

  @override
  State<CharacterInfoScreen> createState() => _CharacterInfoScreenState();
}

class _CharacterInfoScreenState extends State<CharacterInfoScreen> with TickerProviderStateMixin {
  late AnimationController _floatingController;
  late Animation<double> _floatingAnimation;

  @override
  void initState() {
    super.initState();
    // 初始化浮动动画
    _floatingController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _floatingAnimation = Tween<double>(
      begin: -10.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _floatingController,
      curve: Curves.easeInOut,
    ));
    
    // 开始循环动画
    _floatingController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SwipeBackScaffold(
      backgroundColor: const Color(0xFF0a0a1a),
      body: Consumer<GameProvider>(
        builder: (context, gameProvider, child) {
          final player = gameProvider.player!;
          
          return Stack(
            children: [
              // 背景图片
              Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/backgrounds/info_background.png'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              // 主要内容
              Column(
                children: [
                  // 顶部区域 - 返回按钮和等级
                  SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          const Spacer(),
                          // 背包按钮
                          IconButton(
                            onPressed: () => InventoryDialog.show(context),
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: Colors.amber.withOpacity(0.2),
                                border: Border.all(
                                  color: Colors.amber.withOpacity(0.3),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.backpack,
                                color: Colors.amber,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // 等级信息
                          Text(
                            '${player.getLocalizedFullRealmName(AppLocalizations.of(context)!)} ${(player.levelProgress * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(
                              color: Colors.cyan,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // 人物区域 - 减少空间
                  Expanded(
                    flex: 8,
                    child: EquipmentPanel(
                      player: player,
                      floatingAnimation: _floatingAnimation,
                    ),
                  ),
                  // 血条和蓝条
                  HealthManaBar(
                    player: player,
                    gameProvider: gameProvider,
                  ),
                  // 属性信息区域 - 增加空间
                  Expanded(
                    flex: 3,
                    child: CharacterStatsPanel(
                      player: player,
                      gameProvider: gameProvider,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

}
