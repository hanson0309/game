import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/equipment_item.dart';
import '../providers/game_provider.dart';
import '../widgets/swipe_back_wrapper.dart';
import '../widgets/floating_notification.dart';
import '../widgets/equipment_panel.dart';
import '../widgets/inventory_dialog.dart';
import '../widgets/character_stats_panel.dart';
import '../widgets/health_mana_bar.dart';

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
                            '${player.fullRealmName} ${(player.levelProgress * 100).toStringAsFixed(1)}%',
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

  // 一键装备所有可装备的装备
  void _autoEquipAll(BuildContext context) {
    final gameProvider = Provider.of<GameProvider>(context, listen: false);
    final player = gameProvider.player;
    
    if (player == null) return;
    
    int equippedCount = 0;
    List<String> equippedItems = [];
    
    // 遍历背包中的所有装备
    for (final item in List.from(gameProvider.globalInventory)) {
      // 检查是否已经装备了这个物品
      bool alreadyEquipped = gameProvider.equippedItems.any((equipped) => 
        equipped != null && equipped.id == item.id && equipped.name == item.name);
      
      if (alreadyEquipped) continue;
      
      // 根据装备类型找到合适的槽位
      int? targetSlot = _findBestSlotForItem(item, gameProvider);
      
      if (targetSlot != null) {
        // 装备物品
        gameProvider.equipItem(item, targetSlot);
        equippedCount++;
        equippedItems.add(item.name);
        
        // 限制一次最多装备8件（避免过多操作）
        if (equippedCount >= 8) break;
      }
    }
    
    // 显示装备结果
    if (equippedCount > 0) {
      FloatingNotification.showSuccess(
        context,
        '✨ 一键装备完成！装备了 $equippedCount 件装备',
      );
    } else {
      FloatingNotification.showWarning(
        context,
        '💡 没有找到可装备的装备',
      );
    }
  }
  
  // 为装备找到最佳槽位
  int? _findBestSlotForItem(EquipmentItem item, GameProvider gameProvider) {
    // 根据装备名称和属性判断装备类型，然后分配到合适的槽位
    // 槽位分配：0-3左侧，4-7右侧
    
    // 武器类装备 - 优先右上角槽位
    if (item.name.contains('剑') || item.name.contains('刀') || item.name.contains('枪') || item.attackBonus > 0) {
      for (int slot in [4, 5, 6, 7]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }
    
    // 防具类装备 - 优先左侧槽位
    if (item.name.contains('甲') || item.name.contains('盾') || item.name.contains('护') || item.defenseBonus > 0) {
      for (int slot in [0, 1, 2, 3]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }
    
    // 法术类装备 - 优先右侧槽位
    if (item.name.contains('法') || item.name.contains('帽') || item.name.contains('冠') || item.manaBonus > 0) {
      for (int slot in [4, 5, 6, 7]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }
    
    // 饰品类装备 - 优先左侧槽位
    if (item.name.contains('项链') || item.name.contains('戒指') || item.name.contains('护符') || item.healthBonus > 0) {
      for (int slot in [0, 1, 2, 3]) {
        if (gameProvider.equippedItems[slot] == null) return slot;
      }
    }
    
    // 如果没有找到特定类型的槽位，找任意空槽位
    for (int slot = 0; slot < 8; slot++) {
      if (gameProvider.equippedItems[slot] == null) return slot;
    }
    
    return null; // 没有空槽位
  }

}
